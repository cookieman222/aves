import 'package:aves/model/filters/covered/tag.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/widgets/collection/collection_page.dart';
import 'package:aves/widgets/common/extensions/build_context.dart';
import 'package:aves/widgets/common/identity/aves_filter_chip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

// two rows of tag chips, scrolling horizontally
class TagQuickBar extends StatelessWidget {
  static const double height = 2 * (AvesFilterChip.minChipHeight + 8);

  final List<String> tags;

  // when set, the chosen tag is handed over instead of opening a new collection page
  final void Function(String tag, bool reversed)? onSelected;

  const new({super.key, required this.tags, this.onSelected});

  @override
  Widget build(BuildContext context) {
    Widget buildRow(int offset) => Row(
      children: [
        for (var i = offset; i < tags.length; i += 2)
          Padding(
            padding: const EdgeInsets.all(4),
            child: AvesFilterChip(
              filter: TagFilter(tags[i]),
              maxWidth: 200,
              heroType: HeroType.never,
              onTap: (_) => _onTap(context, tags[i]),
            ),
          ),
      ],
    );

    return SizedBox(
      height: height,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [buildRow(0), buildRow(1)],
        ),
      ),
    );
  }

  Future<void> _onTap(BuildContext context, String tag) async {
    final reversed = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(tag),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Add'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.chipActionFilterOut),
          ),
        ],
      ),
    );
    if (reversed == null || !context.mounted) return;

    if (onSelected != null) {
      onSelected!(tag, reversed);
      return;
    }

    await Navigator.maybeOf(context)?.push(
      CollectionPage.buildMaterialPageRoute(
        source: context.read<CollectionSource>(),
        filters: {TagFilter(tag, reversed: reversed)},
      ),
    );
  }
}
