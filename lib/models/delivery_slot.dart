// A delivery time the user can choose on the Checkout screen.
class DeliverySlot {
  String title;
  String time;

  DeliverySlot({required this.title, required this.time});

  // the 3 fixed slots
  static List<DeliverySlot> slots = [
    DeliverySlot(title: 'Express', time: '30-45 min'),
    DeliverySlot(title: 'Today', time: '6-8 PM'),
    DeliverySlot(title: 'Tomorrow', time: '9-11 AM'),
  ];

  // Example: "Express (30-45 min)" - this text is saved in the order
  String text() {
    return '$title ($time)';
  }
}
