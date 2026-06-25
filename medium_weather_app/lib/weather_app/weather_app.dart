import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'city.dart';
import 'screen_builder.dart';
import 'geocoding_service.dart';
import '../theme/app_theme.dart';

class WeatherHomeScreen extends StatefulWidget {
	const WeatherHomeScreen({super.key});

	@override
	State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}


class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
	
	// ==================== MIS VARIABLES ====================
  List<City>  _searchResults = [];
  City?    _selectedCity;
	String? _errorMessage;
	bool    _loading = false;
	double? _longitude;
	double? _latitude;
	int		_currentIndex = 0;

	late final PageController _pageController;
	final TextEditingController _searchController = TextEditingController();
	final List<String> _tabNames = ["Currently", "Today", "Weekly"];
	final List<IconData> _tabIcons = [
		Icons.cloud_outlined,
		Icons.today_outlined,
		Icons.calendar_month_outlined,
	];

	// ==================== INICIALIZACIÓN ====================

	@override
	void initState() {
		super.initState();
		_pageController = PageController();
		_onGeolocationPressed();
	}
	@override
	void dispose() {
		_searchController.dispose();
		_pageController.dispose();
	super.dispose();
	}

		// ==================== SEARCH & GEOCODING ====================

  Future<void> _onSearchSubmitted(String value) async {
    final query = value.trim();
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    final service = GeocodingService();
    final results = await service.searchCity(query);
    setState(() {
      _searchResults = results;
      _loading = false;
      _errorMessage =
          results.isEmpty ? "City not found" : null;
    });
    if (results.length == 1) {  selectCity(results.first);  }
  }
    
  void selectCity(City city) {
    setState(() {
      _selectedCity = city;
      _latitude = city.latitude;
      _longitude = city.longitude;
      _errorMessage = null;
      _searchResults = [];
      _searchController.clear();
    });
  }

		// ==================== GPS FUNCTIONS ====================

	Future<void> _onGeolocationPressed() async {
		bool serviceEnabled;
		LocationPermission permission;
  
		serviceEnabled = await Geolocator.isLocationServiceEnabled();
		if (!serviceEnabled) {
			setState(() {
        _latitude = null;
        _longitude = null;
        _selectedCity = null;
				_errorMessage = "Location services disabled";
			});
			return ;
		}
		permission = await Geolocator.checkPermission();
		if (permission == LocationPermission.denied) {  permission = await Geolocator.requestPermission();  }
		if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
			setState(() {
        _latitude = null;
        _longitude = null;
        _selectedCity = null;
				_errorMessage = permission == LocationPermission.deniedForever ? "Location permission permanently denied" : "Location permission denied";
			});
			return ;
		}
    try {
      Position position = await Geolocator.getCurrentPosition();
      _searchController.clear();
      debugPrint(
        "LAT=${position.latitude} LNG=${position.longitude}",
      );
		  setState(() {
		  	_latitude = position.latitude;
		  	_longitude = position.longitude;
		  	_errorMessage = null;
		  });
    }
    catch (e) { setState(() {
      _latitude = null;
      _longitude = null;
      _errorMessage = "Unable to retrieve location";
    }); }
	}

	// ==================== INTERFAZ ====================

	@override
	Widget build(BuildContext context) {

		return Scaffold(
			// ==================== BARRA SUPERIOR (App Bar) ====================
			appBar: AppBar(
				backgroundColor: primaryCorporativeColor,
				elevation: 0,
				title: Container(
					height: 40,
					decoration: BoxDecoration(
						color: darkBackColor.withValues(alpha: 0.1),
						borderRadius: BorderRadius.circular(12),
					),
					child: TextField(
		 				controller: _searchController,
						textAlignVertical: TextAlignVertical.center,
						style: const TextStyle(color: lightBackColor),
						decoration: InputDecoration(
							hintText: "Search location...",
							hintStyle: const TextStyle(color: lightBackColor),
							suffixIcon: SizedBox(
								width: 96,
								child: Row(
									mainAxisAlignment: MainAxisAlignment.end,
									children: [
										IconButton(icon: const Icon(Icons.search_outlined, color: lightBackColor),
											onPressed: () {
												_onSearchSubmitted(_searchController.text,);
											},
										),
										IconButton(icon: const Icon(Icons.close_outlined, color: lightBackColor),
											onPressed: () {
												setState(() {
                          _searchController.clear();
                          _searchResults = [];
                        });
											}
										),
									]
								),
							),
							border: InputBorder.none,
							contentPadding: EdgeInsets.symmetric(horizontal: 16,),
						),
						onChanged: _onSearchSubmitted,
					),
				),
				actions: [
					IconButton(
						icon: const Icon(Icons.my_location),
						onPressed: _onGeolocationPressed,
					),
				],
			),

			// ==================== CUERPO CENTRAL (Body) ====================
			body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(image: AssetImage('lib/theme/background.png'),
            fit: BoxFit.cover,
            opacity: 0.27,
            )
        ),
        child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [

              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),

              if (_searchResults.isNotEmpty)
                SizedBox(
                  height: constraints.maxHeight * 0.25,
                  child: ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final city = _searchResults[index];

                      return ListTile(
                        title: Text(city.name),
                        subtitle: Text(
                          "${city.region ?? ''}, ${city.country}",
                        ),
                        onTap: () => selectCity(city),
                      );
                    },
                  ),
                ),

              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  children: [
                    Center(child: buildScreenDisplay(_errorMessage, "Currently", _selectedCity)),
                    Center(child: buildScreenDisplay(_errorMessage, "Today", _selectedCity)),
                    Center(child: buildScreenDisplay(_errorMessage, "Weekly", _selectedCity)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      ),

			// ==================== BARRA DE NAVEGACIÓN (Bottom Bar) ====================

			bottomNavigationBar: BottomNavigationBar(
				currentIndex: _currentIndex,
				onTap: (index) {
					setState(() {
						_currentIndex = index;
					});

					_pageController.animateToPage(
						index,
						duration: const Duration(milliseconds: 300),
						curve: Curves.easeInOut,
					);
				},
				backgroundColor: primaryCorporativeColor,
				selectedItemColor: secondaryCorporativeColor,
				unselectedItemColor: lightBackColor,
				
				items: List.generate(3, (index) {
					return BottomNavigationBarItem(
						icon: Icon(_tabIcons[index]),
						label: _tabNames[index],
					);
				}),
			),
		);
	}
}
