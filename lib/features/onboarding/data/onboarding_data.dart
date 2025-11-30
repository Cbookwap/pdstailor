class OnboardingItem {
  final String title;
  final String description;
  final String image; // Use asset path or network URL for now

  OnboardingItem({
    required this.title,
    required this.description,
    required this.image,
  });
}

final List<OnboardingItem> onboardingData = [
  OnboardingItem(
    title: "Design Your Dream",
    description: "Bring your fashion ideas to life with our expert tailoring tools. Sketch, plan, and create.",
    image: "https://images.unsplash.com/photo-1556905055-8f358a7a47b2?q=80&w=2070&auto=format&fit=crop", // Sewing machine/Fabric
  ),
  OnboardingItem(
    title: "Perfect Measurements",
    description: "Keep track of precise measurements for every client. Never miss a detail again.",
    image: "https://images.unsplash.com/photo-1590736969955-71cc94801759?q=80&w=2070&auto=format&fit=crop", // Tape measure
  ),
  OnboardingItem(
    title: "Manage Your Shop",
    description: "Organize orders, track payments, and manage your inventory all in one place.",
    image: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?q=80&w=2070&auto=format&fit=crop", // Shop/Clothing rack
  ),
  OnboardingItem(
    title: "Stay Connected",
    description: "Keep your clients updated on their order status and build lasting relationships.",
    image: "https://images.unsplash.com/photo-1574634534894-89d7576c8259?q=80&w=2070&auto=format&fit=crop", // Happy customer/Phone
  ),
];
