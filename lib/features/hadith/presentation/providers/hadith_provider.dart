import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/hadith_model.dart';
import '../../../../shared/services/hadith_api_service.dart';

final hadithApiProvider = Provider((_) => HadithApiService());

final chaptersProvider = FutureProvider.family<List<HadithChapter>, String>((ref, collection) async {
  return ref.read(hadithApiProvider).getChapters(collection);
});

final hadithsProvider = FutureProvider.family<List<HadithModel>, ({String collection, int chapter})>((ref, args) async {
  return ref.read(hadithApiProvider).getHadiths(args.collection, args.chapter);
});

final selectedCollectionProvider = StateProvider<String>((_) => 'bukhari');
