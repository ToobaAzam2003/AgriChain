class LabTestDefinition {
  final String name;
  final String type;
  final String unit;
  final String description;

  const LabTestDefinition({
    required this.name,
    required this.type,
    this.unit = '',
    this.description = '',
  });
}

class LabTestCatalog {
  static const Map<String, List<LabTestDefinition>> tests = {
    'Honey': [
      LabTestDefinition(
        name: 'Antibiotic Residue',
        type: 'qualitative',
        description: 'Check for prohibited antibiotic residues.',
      ),
      LabTestDefinition(
        name: 'Moisture',
        type: 'numeric',
        unit: '%',
        description: 'Measure moisture content.',
      ),
      LabTestDefinition(
        name: 'Apparent Sucrose',
        type: 'numeric',
        unit: '%',
        description: 'Measure apparent sucrose content.',
      ),
      LabTestDefinition(
        name: 'Reducing Sugar',
        type: 'numeric',
        unit: '%',
        description: 'Measure reducing sugar content.',
      ),
      LabTestDefinition(
        name: 'Acidity',
        type: 'numeric',
        unit: 'meq/kg',
        description: 'Measure free acidity.',
      ),
      LabTestDefinition(
        name: 'HMF',
        type: 'numeric',
        unit: 'mg/kg',
        description: 'Measure hydroxymethylfurfural.',
      ),
      LabTestDefinition(
        name: 'Diastase Activity',
        type: 'numeric',
        unit: 'DN',
        description: 'Measure diastase enzyme activity.',
      ),
      LabTestDefinition(
        name: 'Fiehe Test',
        type: 'qualitative',
        description: 'Screening test related to honey quality.',
      ),
      LabTestDefinition(
        name: 'Visible Contamination',
        type: 'qualitative',
        description: 'Check for visible foreign material.',
      ),
    ],

    'Milk': [
      LabTestDefinition(
        name: 'Antibiotic Residue',
        type: 'qualitative',
        description: 'Check for veterinary drug residues.',
      ),
      LabTestDefinition(
        name: 'Microbiological Quality',
        type: 'qualitative',
        description: 'Assess microbiological safety/quality.',
      ),
      LabTestDefinition(
        name: 'Adulteration',
        type: 'qualitative',
        description: 'Screen for common milk adulteration.',
      ),
      LabTestDefinition(
        name: 'Fat',
        type: 'numeric',
        unit: '%',
        description: 'Measure milk fat content.',
      ),
      LabTestDefinition(
        name: 'Protein',
        type: 'numeric',
        unit: '%',
        description: 'Measure protein content.',
      ),
      LabTestDefinition(
        name: 'Total Solids',
        type: 'numeric',
        unit: '%',
        description: 'Measure total solids.',
      ),
      LabTestDefinition(
        name: 'Contaminant Screening',
        type: 'qualitative',
        description: 'Screen for relevant contaminants.',
      ),
    ],

    'Wheat': [
      LabTestDefinition(
        name: 'Pesticide Residue',
        type: 'qualitative',
        description: 'Screen for pesticide residues.',
      ),
      LabTestDefinition(
        name: 'Heavy Metals',
        type: 'qualitative',
        description: 'Screen for relevant heavy metals.',
      ),
      LabTestDefinition(
        name: 'Moisture',
        type: 'numeric',
        unit: '%',
        description: 'Measure moisture content.',
      ),
      LabTestDefinition(
        name: 'Foreign Matter',
        type: 'numeric',
        unit: '%',
        description: 'Measure foreign matter.',
      ),
      LabTestDefinition(
        name: 'Insect / Infestation Check',
        type: 'qualitative',
        description: 'Check for insects and infestation.',
      ),
      LabTestDefinition(
        name: 'Mycotoxin Screening',
        type: 'qualitative',
        description: 'Screen for relevant mycotoxins where applicable.',
      ),
    ],

    'Rice': [
      LabTestDefinition(
        name: 'Pesticide Residue',
        type: 'qualitative',
        description: 'Screen for pesticide residues.',
      ),
      LabTestDefinition(
        name: 'Heavy Metals',
        type: 'qualitative',
        description: 'Screen for relevant heavy metals.',
      ),
      LabTestDefinition(
        name: 'Moisture',
        type: 'numeric',
        unit: '%',
        description: 'Measure moisture content.',
      ),
      LabTestDefinition(
        name: 'Extraneous Matter',
        type: 'numeric',
        unit: '%',
        description: 'Measure extraneous matter.',
      ),
      LabTestDefinition(
        name: 'Insect / Mite Inspection',
        type: 'qualitative',
        description: 'Check for insects and mites.',
      ),
      LabTestDefinition(
        name: 'Mycotoxin Screening',
        type: 'qualitative',
        description: 'Screen for relevant mycotoxins where applicable.',
      ),
    ],

    'Eggs': [
      LabTestDefinition(
        name: 'Microbiological Safety',
        type: 'qualitative',
        description: 'Assess microbiological safety.',
      ),
      LabTestDefinition(
        name: 'Antibiotic Residue',
        type: 'qualitative',
        description: 'Check for veterinary drug residues.',
      ),
      LabTestDefinition(
        name: 'Contaminant Screening',
        type: 'qualitative',
        description: 'Screen for relevant contaminants.',
      ),
      LabTestDefinition(
        name: 'Shell / Physical Quality',
        type: 'qualitative',
        description: 'Inspect shell and physical quality.',
      ),
    ],
  };

  static List<LabTestDefinition> getTests(String category) {
    final normalizedCategory = category.trim();

    return tests[normalizedCategory] ??
        [
          const LabTestDefinition(
            name: 'General Laboratory Examination',
            type: 'qualitative',
            description: 'General laboratory examination.',
          ),
        ];
  }
}