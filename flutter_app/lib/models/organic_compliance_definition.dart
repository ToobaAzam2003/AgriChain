class OrganicComplianceDefinition {
  final String name;
  final String description;

  const OrganicComplianceDefinition({
    required this.name,
    required this.description,
  });
}

class OrganicComplianceCatalog {
  static const Map<String, List<OrganicComplianceDefinition>> checks = {
    'Honey': [
      OrganicComplianceDefinition(
        name: 'Organic forage / collection area verified',
        description:
            'Confirm that the bees have access to an appropriate organic collection area.',
      ),
      OrganicComplianceDefinition(
        name: 'Hive location verified',
        description:
            'Confirm that the hive location meets the applicable organic requirements.',
      ),
      OrganicComplianceDefinition(
        name: 'Prohibited treatments not used',
        description:
            'Confirm that prohibited substances or treatments were not used.',
      ),
      OrganicComplianceDefinition(
        name: 'Hive management records verified',
        description:
            'Review relevant hive management and treatment records.',
      ),
      OrganicComplianceDefinition(
        name: 'Traceability records available',
        description:
            'Confirm that the honey can be traced to its production source.',
      ),
    ],

    'Milk': [
      OrganicComplianceDefinition(
        name: 'Organic feed verified',
        description:
            'Confirm that the animal feed complies with the applicable organic requirements.',
      ),
      OrganicComplianceDefinition(
        name: 'Prohibited substances not used',
        description:
            'Confirm that prohibited substances were not used in production.',
      ),
      OrganicComplianceDefinition(
        name: 'Animal management records verified',
        description:
            'Review animal management and production records.',
      ),
      OrganicComplianceDefinition(
        name: 'Veterinary treatment records verified',
        description:
            'Review veterinary treatment and medicine records.',
      ),
      OrganicComplianceDefinition(
        name: 'Organic management period verified',
        description:
            'Confirm the applicable organic management period and records.',
      ),
      OrganicComplianceDefinition(
        name: 'Traceability records available',
        description:
            'Confirm traceability from the farm to the milk sample.',
      ),
    ],

    'Wheat': [
      OrganicComplianceDefinition(
        name: 'Organic seed / planting material verified',
        description:
            'Verify the source of seed or planting material.',
      ),
      OrganicComplianceDefinition(
        name: 'Prohibited agricultural inputs not used',
        description:
            'Confirm that prohibited fertilizers, pesticides, or other inputs were not used.',
      ),
      OrganicComplianceDefinition(
        name: 'Farm / field history verified',
        description:
            'Review the relevant field history and production records.',
      ),
      OrganicComplianceDefinition(
        name: 'Organic cultivation practices verified',
        description:
            'Review cultivation practices against the applicable organic requirements.',
      ),
      OrganicComplianceDefinition(
        name: 'Traceability records available',
        description:
            'Confirm traceability from the field to the tested wheat sample.',
      ),
    ],

    'Rice': [
      OrganicComplianceDefinition(
        name: 'Organic seed / planting material verified',
        description:
            'Verify the source of seed or planting material.',
      ),
      OrganicComplianceDefinition(
        name: 'Prohibited agricultural inputs not used',
        description:
            'Confirm that prohibited fertilizers, pesticides, or other inputs were not used.',
      ),
      OrganicComplianceDefinition(
        name: 'Farm / field history verified',
        description:
            'Review the relevant field history and production records.',
      ),
      OrganicComplianceDefinition(
        name: 'Organic cultivation practices verified',
        description:
            'Review cultivation practices against the applicable organic requirements.',
      ),
      OrganicComplianceDefinition(
        name: 'Traceability records available',
        description:
            'Confirm traceability from the field to the tested rice sample.',
      ),
    ],

    'Eggs': [
      OrganicComplianceDefinition(
        name: 'Organic feed verified',
        description:
            'Confirm that poultry feed complies with the applicable organic requirements.',
      ),
      OrganicComplianceDefinition(
        name: 'Poultry management records verified',
        description:
            'Review poultry housing, management, and production records.',
      ),
      OrganicComplianceDefinition(
        name: 'Prohibited substances not used',
        description:
            'Confirm that prohibited substances were not used.',
      ),
      OrganicComplianceDefinition(
        name: 'Veterinary treatment records verified',
        description:
            'Review veterinary treatment and medicine records.',
      ),
      OrganicComplianceDefinition(
        name: 'Organic production period verified',
        description:
            'Confirm the applicable organic production period.',
      ),
      OrganicComplianceDefinition(
        name: 'Flock traceability verified',
        description:
            'Confirm that the eggs can be traced to the relevant flock.',
      ),
    ],
  };

  static List<OrganicComplianceDefinition> getChecks(String category) {
    final normalizedCategory = category.trim();

    return checks[normalizedCategory] ??
        [
          const OrganicComplianceDefinition(
            name: 'Organic production records verified',
            description:
                'Review the available organic production records.',
          ),
          const OrganicComplianceDefinition(
            name: 'Prohibited inputs not used',
            description:
                'Confirm that prohibited inputs were not used.',
          ),
          const OrganicComplianceDefinition(
            name: 'Traceability records available',
            description:
                'Confirm that the product can be traced to its source.',
          ),
        ];
  }
}