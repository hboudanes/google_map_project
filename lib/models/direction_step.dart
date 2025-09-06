class DirectionStep {
  final String instruction;
  final String distance;
  final String duration;

  DirectionStep({
    required this.instruction,
    required this.distance,
    required this.duration,
  });

  factory DirectionStep.fromJson(Map<String, dynamic> json) {
    return DirectionStep(
      instruction: json['instruction'] ?? '',
      distance: json['distance'] ?? '',
      duration: json['duration'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'instruction': instruction,
      'distance': distance,
      'duration': duration,
    };
  }

  @override
  String toString() {
    return 'DirectionStep(instruction: $instruction, distance: $distance, duration: $duration)';
  }
}

