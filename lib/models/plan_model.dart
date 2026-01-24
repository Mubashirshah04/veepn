class PlanModel {
  final String productId;
  final String title;
  final String description;
  final bool mostPopular;

  const PlanModel({required this.productId, required this.title, required this.description, this.mostPopular = false});
}


