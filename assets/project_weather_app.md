# Project: Weather App

> **In one line:** fetch live weather from a REST API, parse JSON into models, show loading / error / data states, and lay it out for phones and tablets.

**Module 1 · Boss levels** · ⏱ 35 min · After: REST API Integration, API Error Handling, Responsive Design

## Why it matters
Networking apps fail in real life – slow connections, bad input, server errors. This project practises the full "request → parse → three UI states" loop that every API-driven app needs.

## API
This example uses the free Open-Meteo API (no key needed):
```text
https://api.open-meteo.com/v1/forecast?latitude=28.61&longitude=77.21&current=temperature_2m,wind_speed_10m,weather_code&daily=temperature_2m_max,temperature_2m_min&timezone=auto
```
Add the `http` package and, on Android, the `INTERNET` permission in the main manifest.

## Step 1 – models
```dart
class Weather {
  final double temperature;
  final double wind;
  final int code;
  final List<DayForecast> days;
  const Weather(this.temperature, this.wind, this.code, this.days);

  factory Weather.fromJson(Map<String, dynamic> j) {
    final c = j['current'] as Map<String, dynamic>;
    final d = j['daily'] as Map<String, dynamic>;
    final dates = (d['time'] as List).cast<String>();
    return Weather(
      (c['temperature_2m'] as num).toDouble(),
      (c['wind_speed_10m'] as num).toDouble(),
      c['weather_code'] as int,
      [
        for (var i = 0; i < dates.length; i++)
          DayForecast(DateTime.parse(dates[i]),
              (d['temperature_2m_min'][i] as num).toDouble(),
              (d['temperature_2m_max'][i] as num).toDouble()),
      ],
    );
  }
}

class DayForecast {
  final DateTime date;
  final double min, max;
  const DayForecast(this.date, this.min, this.max);
}
```

## Step 2 – repository with error handling
```dart
class WeatherRepository {
  WeatherRepository(this._client);
  final http.Client _client;

  Future<Weather> fetch(double lat, double lon) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat', 'longitude': '$lon',
      'current': 'temperature_2m,wind_speed_10m,weather_code',
      'daily': 'temperature_2m_max,temperature_2m_min', 'timezone': 'auto',
    });
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw WeatherException('Server error ${res.statusCode}');
      return Weather.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } on SocketException {
      throw WeatherException('No internet connection');
    } on TimeoutException {
      throw WeatherException('The server took too long');
    } on FormatException {
      throw WeatherException('Unexpected data from server');
    }
  }
}

class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);
}
```

## Step 3 – three UI states
```dart
class _WeatherPageState extends State<WeatherPage> {
  late Future<Weather> _future = widget.repo.fetch(28.61, 77.21);

  void _retry() => setState(() => _future = widget.repo.fetch(28.61, 77.21));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Weather>(
      future: _future,                       // created once, not in build
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          final msg = snap.error is WeatherException ? (snap.error as WeatherException).message : 'Something went wrong';
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(msg), TextButton(onPressed: _retry, child: const Text('Try again')),
          ]));
        }
        return RefreshIndicator(onRefresh: () async { _retry(); await _future; },
            child: WeatherView(weather: snap.data!));
      },
    );
  }
}
```

## Step 4 – responsive layout
```dart
LayoutBuilder(builder: (context, c) {
  final wide = c.maxWidth >= 600;
  final now = CurrentCard(weather: weather);
  final week = ForecastList(days: weather.days);
  return wide
      ? Row(children: [Expanded(child: now), Expanded(flex: 2, child: week)])
      : ListView(children: [now, week]);
});
```

## Level ups
1. Search a city with the Open-Meteo geocoding API.
2. Map `weather_code` to icons and backgrounds.
3. Cache the last result with `shared_preferences` for offline start.
4. Use `geolocator` for the current location (handle denied permission!).

## Common mistakes
- **Creating the future inside `build`** → refetch on every rebuild.
- **Missing INTERNET permission** → works in debug, fails in release.
- **Casting JSON numbers with `as double`** – integers like `25` crash; use `(x as num).toDouble()`.

## Remember it
> **"Fetch in the repository, parse in the model, show loading / error / data in the UI."**

## Mind map
```text
Weather App
├── API: Uri.https · query params · http.get · timeout
├── Models: fromJson · num.toDouble · lists of days
├── Errors: status code · SocketException · Timeout · FormatException → friendly message
├── UI states: loading · error + retry · data · pull to refresh
├── Layout: LayoutBuilder · Row on wide · ListView on narrow
└── Level ups: city search · icons · offline cache · location
```

## Practice
Show "Updated 5 min ago" under the temperature. Where do you store the time?

**Solution**
```text
Store DateTime.now() in the repository/state when a fetch succeeds (or add a
fetchedAt field to Weather), then show
'Updated ${DateTime.now().difference(fetchedAt).inMinutes} min ago'.
```

## Connects to
- Course complete! Revisit [Clean Architecture](assets/clean_architecture_basics.md) to scale this app up.
- Uses: [REST API Integration](assets/rest_api_integration.md), [API Error Handling](assets/api_error_handling.md), [Responsive Design](assets/responsive_design_basics.md).

## Reference
- Open-Meteo API docs: https://open-meteo.com/en/docs
- Flutter cookbook, *Fetch data from the internet*: https://docs.flutter.dev/cookbook/networking/fetch-data
