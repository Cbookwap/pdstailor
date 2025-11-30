class MeasurementTemplates {
  static const Map<String, List<String>> templates = {
    'Male': [
      'Neck', 'Chest', 'Shoulder', 'Sleeve Length', 'Shirt Length', 
      'Waist', 'Thigh', 'Knee', 'Ankle', 'Trouser Length'
    ],
    'Female': [
      'Bust', 'Under Bust', 'Waist', 'Hips', 'Shoulder', 
      'Sleeve Length', 'Blouse Length', 'Skirt Length', 'Gown Length'
    ],
    'Child': [
      'Chest', 'Waist', 'Shoulder', 'Length', 'Sleeve'
    ],
    'Native': [
      'Agbada Length', 'Cap Size', 'Buba Length', 'Sokoto Length'
    ]
  };

  static List<String> getTemplate(String name) => templates[name] ?? [];
}
