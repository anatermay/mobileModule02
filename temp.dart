// =============================================================================
//  PISCINE MOBILE - MÓDULO 02: MEDIUM WEATHER APP
//  En este nivel, el código está mucho más organizado y "limpio".
//  Hemos dividido la aplicación en diferentes archivos para que sea más fácil de mantener.
// =============================================================================

import 'package:flutter/material.dart';
// Importamos la pantalla principal desde otro archivo.
// Es como si el mando a distancia (main.dart) llamara a la televisión (weather_home.dart).
import 'screens/weather_home.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medium Weather',
      debugShowCheckedModeBanner: false,
      
      // Mantenemos el estilo oscuro que ya conocemos.
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
      ),
      
      // Lanzamos la pantalla principal.
      home: const WeatherHomeScreen(),
    );
  }
}

// =============================================================================
//  VISTA SEMANAL: El pronóstico de los próximos 7 días
//  Muestra una lista con las temperaturas máximas y mínimas de la semana.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather_data.dart';

class WeeklyView extends StatelessWidget {
  final String locationName;
  final List<DailyWeather> dailyData; // Datos de cada día de la semana.

  const WeeklyView({
    super.key,
    required this.locationName,
    required this.dailyData,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        // Cabecera con la ciudad.
        Text(locationName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center),
        const SizedBox(height: 20),
        
        // Si no hay datos, avisamos.
        if (dailyData.isEmpty)
          const Expanded(child: Center(child: Text("No data available")))
        else
          // Lista de días de la semana.
          Expanded(
            child: ListView.builder(
              itemCount: dailyData.length,
              itemBuilder: (context, index) {
                final day = dailyData[index];
                // El primer elemento de la lista es siempre hoy.
                final isToday = index == 0;

                return Card(
                  color: Colors.white.withValues(alpha: 0.05),
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Row(
                      children: [
                        // Columna 1: El día (Ej: Monday o "Today").
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isToday ? "Today" : DateFormat('EEEE').format(day.date),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isToday ? Colors.blue : Colors.white,
                                ),
                              ),
                              Text(
                                DateFormat('dd/MM').format(day.date),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        
                        // Columna 2: Icono y descripción (Ej: Soleado).
                        Expanded(
                          flex: 3,
                          child: Row(
                            children: [
                              Icon(WeatherData.getWeatherIcon(day.weatherCode),
                                  color: Colors.blueAccent),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  WeatherData.getWeatherDescription(day.weatherCode),
                                  style: const TextStyle(fontSize: 13),
                                  overflow: TextOverflow.ellipsis, // Si es muy largo, pone "..."
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Columna 3: Temperaturas máxima (naranja) y mínima (azul).
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "${day.maxTemp.toInt()}°C",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orangeAccent),
                              ),
                              Text(
                                "${day.minTemp.toInt()}°C",
                                style: const TextStyle(color: Colors.lightBlueAccent),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

// =============================================================================
//  VISTA DE HOY: Pronóstico por horas
//  Aquí mostramos una lista con lo que pasará en las próximas 24 horas.
// =============================================================================

import 'package:flutter/material.dart';
// 'intl' es una librería para manejar fechas de forma fácil (como el formato 24h).
import 'package:intl/intl.dart';
import '../models/weather_data.dart';

class TodayView extends StatelessWidget {
  final String locationName;
  final List<HourlyWeather> hourlyData; // Una lista con datos de cada hora.

  const TodayView({
    super.key,
    required this.locationName,
    required this.hourlyData,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now(); // Miramos qué hora es ahora mismo.
    
    // Filtramos los datos para mostrar solo el futuro (las próximas 24 horas).
    final filteredHourly = hourlyData
        .where((h) => h.time.isAfter(now.subtract(const Duration(hours: 1))))
        .take(24)
        .toList();

    return Column(
      children: [
        const SizedBox(height: 20),
        // Cabecera con el nombre de la ciudad.
        Text(locationName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center),
        const SizedBox(height: 20),
        
        // Si no hay datos, mostramos un mensaje de aviso.
        if (filteredHourly.isEmpty)
          const Expanded(child: Center(child: Text("No data available")))
        else
          // Si hay datos, usamos un 'ListView.builder'.
          // Es como una cinta transportadora que fabrica solo las tarjetas que caben en pantalla.
          Expanded(
            child: ListView.builder(
              itemCount: filteredHourly.length,
              itemBuilder: (context, index) {
                final hour = filteredHourly[index];
                
                // Cada hora es una "Card" (tarjeta) con estilo elegante.
                return Card(
                  color: Colors.white.withValues(alpha: 0.05), // Casi transparente.
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: ListTile(
                    // A la izquierda: La hora formateada (Ej: 14:00).
                    leading: Text(
                      DateFormat('HH:00').format(hour.time),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    // En el centro: Temperatura.
                    title: Text("${hour.temperature.toStringAsFixed(1)}°C"),
                    // Debajo: Descripción del cielo.
                    subtitle: Text(WeatherData.getWeatherDescription(hour.weatherCode)),
                    // A la derecha: Icono del tiempo y velocidad del viento.
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min, // Que ocupe el mínimo espacio posible.
                      children: [
                        Icon(WeatherData.getWeatherIcon(hour.weatherCode),
                            color: Colors.blueAccent),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Icon(Icons.air, size: 16, color: Colors.grey),
                            Text("${hour.windSpeed.toInt()} km/h",
                                style: const TextStyle(fontSize: 10)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

// =============================================================================
//  VISTA ACTUAL: ¿Qué tiempo hace ahora mismo?
//  Este pequeño componente (widget) solo se encarga de mostrar los datos de hoy.
// =============================================================================

import 'package:flutter/material.dart';
import '../models/weather_data.dart';

class CurrentlyView extends StatelessWidget {
  // Los datos que este widget necesita para funcionar.
  final String locationName;       // El nombre de la ciudad.
  final CurrentWeather? current;   // Los datos del tiempo (temperatura, etc).
  final String? description;      // "Soleado", "Nublado", etc.

  // Constructor: Le pasamos los datos al crear el widget.
  const CurrentlyView({
    super.key,
    required this.locationName,
    this.current,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center, // Todo centrado en vertical.
      children: [
        // Nombre de la ubicación en letra mediana.
        Text(locationName, 
            style: const TextStyle(fontSize: 24), 
            textAlign: TextAlign.center),
            
        // Si tenemos datos del tiempo, los mostramos.
        if (current != null) ...[
          // Temperatura en tamaño gigante (72). 'toStringAsFixed(1)' quita decimales extra.
          Text("${current!.temperature.toStringAsFixed(1)}°C", 
              style: const TextStyle(fontSize: 72)),
          
          // Descripción del cielo (Ej: Lluvia moderada).
          if (description != null) 
            Text(description!, style: const TextStyle(fontSize: 22)),
            
          // Velocidad del viento.
          Text("Wind speed: ${current!.windSpeed.toStringAsFixed(1)} km/h"),
        ],
      ],
    );
  }
}

// =============================================================================
//  SERVICIO METEOROLÓGICO: EL CARTERO DE INTERNET
//  Este archivo es el encargado de viajar a las bases de datos mundiales
//  en internet para preguntar: "¿Qué tiempo hace en esta ciudad?" o 
//  "¿Dónde está esta ciudad que ha escrito el usuario?".
// =============================================================================

import 'dart:convert'; // Para traducir el texto de internet a mapas de datos.
import 'package:http/http.dart' as http; // El "barco" que viaja por internet.

import '../models/weather_data.dart'; // Nuestra plantilla de datos.

class WeatherService {
  // Direcciones de las oficinas de datos (APIs) de Open-Meteo.
  // Una oficina sirve para buscar nombres de ciudades (Geocoding).
  static const String _geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  // La otra oficina sirve para saber el tiempo (Forecast).
  static const String _weatherUrl = 'https://api.open-meteo.com/v1/forecast';

  // --- FUNCIÓN PARA SUGERIR CIUDADES MIENTRAS ESCRIBES ---
  Future<List<dynamic>> getSuggestions(String query) async {
    // Si solo hay una o dos letras, no buscamos nada para no trabajar de más.
    if (query.length < 3) return [];
    
    try {
      // Preparamos la carta con la dirección y el nombre de la ciudad a buscar.
      final url = Uri.parse('$_geocodingUrl?name=$query&count=5&language=en');
      // Enviamos el mensaje por internet y esperamos la respuesta (await).
      final response = await http.get(url);
      
      // Si la oficina de internet responde con un "200" (OK / Correcto)...
      if (response.statusCode == 200) {
        // Traducimos el texto (JSON) que nos envían a un formato que Flutter entienda.
        final data = json.decode(response.body);
        return data['results'] ?? []; // Devolvemos la lista de ciudades encontradas.
      }
    } catch (e) {
      // Manejo de errores silencioso.
    }
    return []; // Si algo falla, devolvemos una lista vacía.
  }

  // --- FUNCIÓN PARA PEDIR EL TIEMPO REAL ---
  Future<WeatherData?> fetchWeather(double lat, double lon) async {
    try {
      // Pedimos datos de temperatura, lluvia y viento para las coordenadas (Lat, Lon).
      // Pedimos datos actuales, por horas y por días.
      final url = Uri.parse(
        '$_weatherUrl?'
        'latitude=$lat&longitude=$lon'
        '&current=temperature_2m,weather_code,wind_speed_10m'
        '&hourly=temperature_2m,weather_code,wind_speed_10m'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min'
        '&timezone=auto'
      );

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Usamos nuestro "traductor especializado" para convertir el JSON en un objeto WeatherData.
        return WeatherData.fromJson(data);
      }
    } catch (e) {
      // Error silencioso.
    }
    return null;
  }

  // --- FUNCIÓN PARA TRADUCIR COORDENADAS A NOMBRE DE CIUDAD ---
  // Útil cuando usamos el GPS y no sabemos cómo se llama el sitio donde estamos.
  Future<String?> getCityName(double lat, double lon) async {
    try {
      // Usamos la API de BigDataCloud para geocodificación inversa (gratuita y sin registro).
      final url = Uri.parse('https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$lat&longitude=$lon&localityLanguage=en');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final city = data['city'] ?? data['locality'] ?? '';
        final region = data['principalSubdivision'] ?? '';
        final country = data['countryName'] ?? '';
        
        if (city.isNotEmpty) {
          return "$city, $region, $country";
        }
        return "$region, $country";
      }
    } catch (e) {
      // Error silencioso.
    }
    return null;
  }

  // --- FUNCIÓN PARA BUSCAR UNA CIUDAD CONCRETA ---
  Future<dynamic> searchCity(String query) async {
    try {
      final url = Uri.parse('$_geocodingUrl?name=$query&count=10&language=en');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          // Devolvemos el primer resultado de la búsqueda.
          return data['results'][0];
        }
      }
    } catch (e) {
      // Error silencioso.
    }
    return null;
  }
}

// =============================================================================
//  SERVICIO DE LOCALIZACIÓN: EL EXPERTO EN GPS
//  Este archivo se encarga de hablar con los satélites y el móvil para 
//  saber exactamente en qué parte del mundo está el usuario.
// =============================================================================

// Importamos 'geolocator', que es como la antena de nuestra app.
import 'package:geolocator/geolocator.dart';

class LocationService {
  
  // 'Future<Position?>' significa que esta función es como un "encargo".
  // Lleva tiempo obtener la posición, así que el programa esperará a que el satélite responda.
  // 'Position' es un objeto que guarda Latitud y Longitud.
  Future<Position?> getCurrentLocation() async {
    
    // 1. Primero, preguntamos si el GPS del móvil está encendido.
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Si está apagado, lanzamos un aviso para que el usuario lo encienda.
      throw 'Los servicios de ubicación están desactivados en tu móvil.';
    }

    // 2. Preguntamos si el usuario nos ha dado permiso para usar el GPS.
    // Es por seguridad, las apps no pueden espiarte sin permiso.
    LocationPermission permission = await Geolocator.checkPermission();
    
    // Si el permiso ha sido denegado...
    if (permission == LocationPermission.denied) {
      // ...le pedimos permiso amablemente al usuario con una ventanita.
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Si sigue diciendo que no, no podemos hacer nada.
        throw 'Permiso de ubicación denegado por el usuario.';
      }
    }

    // Si el usuario bloqueó los permisos para siempre en los ajustes...
    if (permission == LocationPermission.deniedForever) {
      throw 'Permiso de ubicación bloqueado permanentemente en ajustes.';
    }

    // 3. Si los permisos son correctos, pedimos la posición.
    return await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.medium),
    );
  }
}

// =============================================================================
//  WEATHER HOME: EL CORAZÓN DE NUESTRA APP DE CLIMA
//  Aquí es donde ocurre la magia: buscamos ciudades, usamos el GPS y 
//  mostramos los datos del tiempo reales (o simulados).
// =============================================================================

import 'package:flutter/material.dart';
// Importamos herramientas para saber dónde está el usuario (GPS).
import 'package:geolocator/geolocator.dart';

// Importamos nuestros propios "especialistas" (servicios).
import '../services/weather_service.dart';   // El experto en el tiempo.
import '../services/location_service.dart';  // El experto en mapas y GPS.

// Importamos los dibujos de cada sección.
import '../widgets/currently_view.dart';
import '../widgets/today_view.dart';
import '../widgets/weekly_view.dart';
import '../models/weather_data.dart'; // El formato de los datos.

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  // === ESTADO (LA MEMORIA DE LA PANTALLA) ===
  
  int _currentIndex = 0;           // ¿En qué pestaña estamos?
  late PageController _pageController; // Controla el deslizamiento entre pestañas.
  bool _isLoading = false;         // ¿Estamos esperando datos de internet? (La ruedita girando).
  String _errorMessage = "";       // Por si algo sale mal (ej: sin internet).
  String _locationName = "Unknown Location"; // El nombre del sitio donde estamos.

  // Aquí guardaremos toda la información del tiempo cuando llegue.
  WeatherData? _weatherData;

  // Creamos a nuestros especialistas.
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  // Herramientas para el buscador de ciudades.
  List<dynamic> _suggestions = []; // Lista de ciudades que coinciden con lo que escribimos.
  final TextEditingController _searchController = TextEditingController(); // Controla el texto del buscador.

  // Esta función se ejecuta UNA VEZ al abrir la app.
  @override
  void initState() {
    super.initState();
    // Inicializamos el controlador para el PageView.
    _pageController = PageController(initialPage: _currentIndex);
    // Le decimos al buscador que nos avise cada vez que el usuario escriba algo.
    _searchController.addListener(() => setState(() {}));
    // Nada más empezar, intentamos saber dónde está el usuario.
    _getCurrentLocation();
  }

  @override
  void dispose() {
    // Limpiamos los controladores para liberar memoria.
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // --- FUNCIÓN PARA USAR EL GPS ---
  // 'Future<void>' significa que es una tarea que lleva tiempo (como pedir comida).
  // 'async' permite que la app no se congele mientras espera.
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true; // Empezamos a cargar.
      _errorMessage = "";
    });
    try {
      // Le pedimos al especialista de localización la posición actual.
      Position? position = await _locationService.getCurrentLocation();
      if (!mounted) return;

      if (position != null) {
        // Si tenemos la posición, buscamos el tiempo para esas coordenadas.
        await _updateWeather(position.latitude, position.longitude);
        if (!mounted) return;

        // Y también buscamos cómo se llama ese sitio (Ciudad, País).
        String? name = await _weatherService.getCityName(position.latitude, position.longitude);
        if (!context.mounted) return;

        if (name != null) setState(() => _locationName = name);
      }
    } catch (e) {
      // Si hay un error con el GPS (denegado o apagado), informamos.
      if (mounted) {
        setState(() => _errorMessage = "Geolocation is not available. Please check your GPS settings or permissions.");
      }
    } finally {
      // Terminemos bien o mal, ya no estamos cargando.
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- FUNCIÓN PARA ACTUALIZAR EL TIEMPO ---
  Future<void> _updateWeather(double lat, double lon) async {
    // Pedimos al experto en clima los datos para esa latitud y longitud.
    final data = await _weatherService.fetchWeather(lat, lon);
    
    if (!mounted) return;

    if (data != null) {
      setState(() {
        _weatherData = data; // Guardamos los datos.
        _errorMessage = "";  // Limpiamos errores anteriores.
      });
    } else {
      setState(() {
        _weatherData = null; // Limpiamos datos viejos si falla la conexión.
        _errorMessage = "Could not connect to the weather service. Please check your internet connection.";
      });
    }
  }

  // --- LÓGICA DEL BUSCADOR ---
  void _onSearchChanged(String query) async {
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _errorMessage = "";
      });
      return;
    }
    // Buscamos ciudades que se llamen parecido a lo que el usuario escribe.
    final suggestions = await _weatherService.getSuggestions(query);

    if (!mounted) return;

    setState(() {
      _suggestions = suggestions;
      // Si ha escrito mucho y no sale nada, avisamos que la ciudad es inválida.
      if (query.length >= 3 && suggestions.isEmpty) {
        _errorMessage = "The city name is invalid or does not exist.";
      } else {
        _errorMessage = "";
      }
    });
  }

  void _selectCity(dynamic city) async {
    // Escondemos el teclado AL PRINCIPIO, antes de cualquier 'await'.
    // Así evitamos el warning de "usar el context tras una espera".
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = "";
      // Formateamos el nombre (Ej: Málaga, Andalusia, Spain).
      _locationName = "${city['name']}, ${city['admin1'] ?? ''}, ${city['country']}";
      _suggestions = []; // Cerramos la lista de sugerencias.
      _searchController.text = city['name']; // Ponemos el nombre en el cuadro.
    });

    // Llamamos a la actualización (que es asíncrona).
    await _updateWeather(city['latitude'], city['longitude']);
    
    if (!context.mounted) return;
    setState(() => _isLoading = false);
  }

  // ==================== DIBUJO DE LA INTERFAZ ====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barra superior con el buscador.
      appBar: _buildAppBar(),
      body: SafeArea(
        // 'Stack' permite poner cosas unas encima de otras (como capas).
        // Aquí ponemos el contenido de fondo y la lista de sugerencias encima.
        child: Stack(
          children: [
            _buildMainContent(), // El contenido principal (el tiempo).
            if (_suggestions.isNotEmpty) _buildSuggestionsList(), // La lista desplegable de búsqueda.
          ],
        ),
      ),
      // Menú inferior para cambiar entre "Ahora", "Hoy" y "Semana".
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          // Al pulsar en el menú, animamos el cambio de página.
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.sunny), label: "Currently"),
          BottomNavigationBarItem(icon: Icon(Icons.today), label: "Today"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Weekly"),
        ],
      ),
    );
  }

  // --- CONSTRUCTOR DE LA BARRA SUPERIOR ---
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Search Location...",
          hintStyle: const TextStyle(color: Colors.white60),
          prefixIcon: const Icon(Icons.search, color: Colors.white),
          // Si hay texto, mostramos una 'X' para borrarlo rápido.
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _suggestions = []);
                  },
                )
              : null,
          border: InputBorder.none,
        ),
        onChanged: _onSearchChanged,
        onSubmitted: (value) async {
          // Si el usuario pulsa Enter, elegimos la primera sugerencia.
          if (_suggestions.isNotEmpty) {
            _selectCity(_suggestions[0]);
          } else {
            // Si no hay sugerencias, intentamos buscar directamente.
            final city = await _weatherService.searchCity(value);
            if (!mounted) return;
            if (city != null) _selectCity(city);
          }
        },
      ),
      actions: [
        // Botón para usar el GPS.
        IconButton(
          icon: const Icon(Icons.my_location),
          onPressed: _getCurrentLocation,
        ),
      ],
    );
  }

  // --- CONSTRUCTOR DEL CONTENIDO PRINCIPAL ---
  Widget _buildMainContent() {
    return Column(
      children: [
        // Si hay un error (ej: sin conexión), lo mostramos en rojo arriba.
        if (_errorMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(_errorMessage, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
          ),
        // Si estamos cargando, mostramos la ruedita girando.
        if (_isLoading)
          const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),
        
        // Aquí mostramos las vistas en un PageView para permitir el deslizamiento lateral.
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              // Si el usuario desliza con el dedo, actualizamos el índice del menú inferior.
              setState(() => _currentIndex = index);
            },
            children: [
              _buildCurrentlyTab(),
              _buildTodayTab(),
              _buildWeeklyTab(),
            ],
          ),
        ),
      ],
    );
  }

  // --- CONSTRUCTOR DE LA LISTA DE SUGERENCIAS ---
  Widget _buildSuggestionsList() {
    return Container(
      // Ponemos un fondo casi opaco para que no se vea lo de atrás mientras buscamos.
      color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.95),
      child: ListView.builder(
        itemCount: _suggestions.length,
        itemBuilder: (context, index) {
          final city = _suggestions[index];
          return ListTile(
            title: Text(city['name'] ?? ''),
            subtitle: Text("${city['admin1'] ?? ''}, ${city['country'] ?? ''}"),
            onTap: () => _selectCity(city), // Al tocar una ciudad, la seleccionamos.
          );
        },
      ),
    );
  }

  // --- VISTAS DE LAS PESTAÑAS ---
  
  Widget _buildCurrentlyTab() {
    // Vista ACTUAL. Usamos LayoutBuilder para que se adapte a cualquier tamaño de pantalla.
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: CurrentlyView(
                locationName: _locationName,
                current: _weatherData?.current,
                // Traducimos el código numérico del tiempo (ej: 0) a algo humano (ej: "Soleado").
                description: _weatherData != null
                    ? WeatherData.getWeatherDescription(_weatherData!.current.weatherCode)
                    : null,
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTodayTab() {
    // Vista de HOY (pronóstico por horas).
    return TodayView(
      locationName: _locationName,
      hourlyData: _weatherData?.hourly ?? [],
    );
  }

  Widget _buildWeeklyTab() {
    // Vista de la SEMANA.
    return WeeklyView(
      locationName: _locationName,
      dailyData: _weatherData?.daily ?? [],
    );
  }
}

// =============================================================================
//  MODELOS DE DATOS: EL TRADUCTOR DE LA APP
//  Cuando pedimos el tiempo a internet, nos llega un texto gigante y feo (JSON).
//  Este archivo es como un "traductor" que convierte ese texto en objetos 
//  limpios y fáciles de usar en nuestras pantallas.
// =============================================================================

import 'package:flutter/material.dart';

// 'WeatherData' es el paquete completo que contiene todo lo que necesitamos:
// El tiempo de ahora, el de las próximas horas y el de los próximos días.
class WeatherData {
  final CurrentWeather current;      // Información de "ahora".
  final List<HourlyWeather> hourly;  // Una lista con las próximas horas.
  final List<DailyWeather> daily;    // Una lista con los próximos días.

  // El constructor: nos dice que para crear un 'WeatherData' necesitamos esos 3 datos.
  WeatherData({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  // 'factory WeatherData.fromJson' es como un obrero especializado.
  // Su trabajo es coger un mapa de datos (JSON) y repartirlo en los sitios correctos.
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    // Sacamos las piezas individuales del gran paquete 'json'.
    final currentJson = json['current'];
    final hourlyJson = json['hourly'];
    final dailyJson = json['daily'];

    // --- PROCESANDO LAS HORAS ---
    // Como las horas vienen en listas separadas, tenemos que unirlas nosotros.
    final List<HourlyWeather> hourlyList = [];
    for (int i = 0; i < (hourlyJson['time'] as List).length; i++) {
      hourlyList.add(HourlyWeather(
        time: DateTime.parse(hourlyJson['time'][i]), // Convertimos texto en una "Fecha" real.
        temperature: hourlyJson['temperature_2m'][i].toDouble(),
        weatherCode: hourlyJson['weather_code'][i],
        windSpeed: hourlyJson['wind_speed_10m'][i].toDouble(),
      ));
    }

    // --- PROCESANDO LOS DÍAS ---
    final List<DailyWeather> dailyList = [];
    for (int i = 0; i < (dailyJson['time'] as List).length; i++) {
      dailyList.add(DailyWeather(
        date: DateTime.parse(dailyJson['time'][i]),
        maxTemp: dailyJson['temperature_2m_max'][i].toDouble(),
        minTemp: dailyJson['temperature_2m_min'][i].toDouble(),
        weatherCode: dailyJson['weather_code'][i],
      ));
    }

    // Finalmente, montamos el objeto 'WeatherData' con todo lo que hemos preparado.
    return WeatherData(
      current: CurrentWeather(
        temperature: currentJson['temperature_2m'].toDouble(),
        windSpeed: currentJson['wind_speed_10m'].toDouble(),
        weatherCode: currentJson['weather_code'],
      ),
      hourly: hourlyList,
      daily: dailyList,
    );
  }

  // --- DICCIONARIO DE TRADUCCIÓN (CÓDIGO -> TEXTO) ---
  // Las estaciones meteorológicas mandan números (0, 1, 2...). 
  // Esta función traduce esos números a palabras que entendamos.
  static String getWeatherDescription(int code) {
    if (code == 0) return "Clear sky";
    if (code <= 3) return "Mainly clear";
    if (code <= 48) return "Fog";
    if (code <= 67) return "Rain";
    if (code <= 86) return "Snow";
    return "Thunderstorm";
  }

  // --- DICCIONARIO DE ICONOS (CÓDIGO -> DIBUJO) ---
  // Lo mismo, pero para elegir qué dibujito poner en pantalla.
  static IconData getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.wb_cloudy_outlined;
    if (code <= 48) return Icons.wb_cloudy;
    if (code <= 67) return Icons.umbrella;
    if (code <= 86) return Icons.ac_unit;
    return Icons.thunderstorm;
  }
}

// === MINI-PLANTILLAS DE DATOS ===
// Estas clases son como "fichas" con los huecos listos para rellenar.

// Ficha para el tiempo actual.
class CurrentWeather {
  final double temperature;
  final double windSpeed;
  final int weatherCode;

  CurrentWeather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
  });
}

// Ficha para una hora concreta.
class HourlyWeather {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final double windSpeed;

  HourlyWeather({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
  });
}

// Ficha para un día concreto.
class DailyWeather {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  DailyWeather({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });
}