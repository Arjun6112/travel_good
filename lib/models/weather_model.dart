class Weather {
  final String cityName;
  final double tempC;
  final int humidity;
  final double windSpeedMs;
  final String condition;
  final String description;
  final int visibility;
  final double feelsLikeC;

  Weather({
    required this.cityName,
    required this.tempC,
    required this.humidity,
    required this.windSpeedMs,
    required this.condition,
    required this.description,
    required this.visibility,
    required this.feelsLikeC,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'] ?? 'Unknown',
      tempC: (json['main']['temp'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      windSpeedMs: (json['wind']['speed'] as num).toDouble(),
      condition: json['weather'][0]['main'] ?? 'Clear',
      description: json['weather'][0]['description'] ?? 'No description',
      visibility: json['visibility'] ?? 10000,
      feelsLikeC: (json['main']['feels_like'] as num).toDouble(),
    );
  }

  double get travelScore {
    double score = 100;

    if (tempC < 18) {
      score -= (18 - tempC) * 3;
    } else if (tempC > 26) {
      score -= (tempC - 26) * 4;
    }

    if (humidity > 60) {
      score -= (humidity - 60) * 0.5;
    } else if (humidity < 30) {
      score -= (30 - humidity) * 0.3;
    }
    if (condition.toLowerCase().contains('rain')) score -= 40;
    if (condition.toLowerCase().contains('snow')) score -= 50;
    if (condition.toLowerCase().contains('storm')) score -= 60;

    return score.clamp(0.0, 100.0);
  }

  String get recommendationText {
    if (travelScore >= 80) return "Excellent for travel. Enjoy!";
    if (travelScore >= 60) return "Good weather, standard precautions advised.";
    return "Weather is not ideal for travel right now.";
  }

  String get packingTip {
    if (tempC < 15) return "Pack warm layers and a jacket.";
    if (tempC > 30) return "Light clothes & stay hydrated.";
    if (condition.toLowerCase().contains('rain')) return "Bring an umbrella.";
    return "Casual outdoor wear is fine.";
  }
}
