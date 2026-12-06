import '../utils/firestore_parse.dart';

// One banner of the Home screen. Comes from the "banners" collection.
class HeroBanner {
  String id;
  String tag;
  String title;
  String buttonLabel;
  String categoryId;
  String imageBack;
  String imageFront;
  DateTime? startsAt; // optional
  DateTime? endsAt; // optional

  HeroBanner({
    required this.id,
    required this.tag,
    required this.title,
    required this.buttonLabel,
    required this.categoryId,
    required this.imageBack,
    required this.imageFront,
    this.startsAt,
    this.endsAt,
  });

  factory HeroBanner.fromFirestore(String id, Map<String, dynamic> data) {
    return HeroBanner(
      id: id,
      tag: FsParse.toStr(data['tag']),
      title: FsParse.toStr(data['title']),
      buttonLabel: FsParse.toStr(data['buttonLabel'], 'Shop now'),
      categoryId: FsParse.toStr(data['categoryId']),
      imageBack: FsParse.toStr(data['imageBack']),
      imageFront: FsParse.toStr(data['imageFront']),
      startsAt: FsParse.toDate(data['startsAt']),
      endsAt: FsParse.toDate(data['endsAt']),
    );
  }

  // is the banner showing now? (between start and end date)
  bool isLive() {
    DateTime now = DateTime.now();
    if (startsAt != null && startsAt!.isAfter(now)) return false;
    if (endsAt != null && endsAt!.isBefore(now)) return false;
    return true;
  }
}
