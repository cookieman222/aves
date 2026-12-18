import 'package:aves/model/settings/settings.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/model/source/tag.dart';
import 'package:aves/widgets/common/basic/scaffold.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AllViewExcludedTagsPage extends StatelessWidget {
  static const routeName = '/settings/all_view_excluded_tags';

  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final source = context.read<CollectionSource>();
    final excluded = context.select<Settings, String>((s) => (s.allViewExcludedTags.toList()..sort()).join('\n'));
    final excludedTags = excluded.isEmpty ? <String>{} : excluded.split('\n').toSet();
    // also list chosen tags that no item has anymore, so they can be unchecked
    final tags = {...source.sortedTags, ...excludedTags}.toList()..sort(compareAsciiUpperCaseNatural);

    return AvesScaffold(
      appBar: AppBar(
        title: const Text('Exclude tags from All Collection'),
      ),
      body: SafeArea(
        child: tags.isEmpty
            ? const Center(child: Text('No tags yet'))
            : ListView.builder(
                itemCount: tags.length,
                itemBuilder: (context, index) {
                  final tag = tags[index];
                  return SwitchListTile(
                    title: Text(tag),
                    value: excludedTags.contains(tag),
                    onChanged: (v) {
                      final newTags = settings.allViewExcludedTags;
                      v ? newTags.add(tag) : newTags.remove(tag);
                      settings.allViewExcludedTags = newTags;
                    },
                  );
                },
              ),
      ),
    );
  }
}
