import 'package:flutter/material.dart';

/// Mapeia nomes de ícones semânticos vindos dos JSONs para IconData do Material.
IconData clinicalIconFromName(String? name) {
  return switch (name) {
    'cardiology' => Icons.favorite_rounded,
    'monitor_heart' => Icons.monitor_heart_rounded,
    'ecg_heart' => Icons.monitor_heart_outlined,
    'pulmonology' => Icons.air_rounded,
    'gastroenterology' => Icons.local_hospital_rounded,
    'neurology' => Icons.psychology_rounded,
    'water_drop' => Icons.water_drop_rounded,
    'biotech' => Icons.biotech_rounded,
    'accessibility' => Icons.accessibility_new_rounded,
    'male' => Icons.male_rounded,
    'female' => Icons.female_rounded,
    'emergency' => Icons.emergency_rounded,
    'hub' => Icons.hub_rounded,
    'pest_control' => Icons.pest_control_rounded,
    'thermostat' => Icons.thermostat_rounded,
    'warning' => Icons.warning_amber_rounded,
    'medication' => Icons.medication_rounded,
    'restaurant' => Icons.restaurant_rounded,
    _ => Icons.medical_information_rounded,
  };
}
