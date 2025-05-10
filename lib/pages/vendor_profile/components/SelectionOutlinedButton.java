class SelectionOutlinedButton<T> extends StatelessWidget {
  SelectionOutlinedButton({
    super.key,
    this.selected,
    required this.hintText,
    this.items = const [],
    required this.onSelected,
    required this.textBuilder,
  });
  final T? selected;
  final String hintText;
  final List<T> items;
  final ValueChanged<T> onSelected;
  final String Function(T) textBuilder;

  final _isOpenedValueNotifier = ValueNotifier<bool>(false);

  void _onOpened() =>
      _isOpenedValueNotifier.value = !_isOpenedValueNotifier.value;

  void _onCanceled() =>
      _isOpenedValueNotifier.value = !_isOpenedValueNotifier.value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return PopupMenuButton<T>(
          onOpened: _onOpened,
          onCanceled: _onCanceled,
          offset: const Offset(0, 4.0),
          position: PopupMenuPosition.under,
          color: Colors.white,
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          itemBuilder: (BuildContext context) {
            return items.map(
              (item) {
                return PopupMenuItem<T>(
                  key: ValueKey<T>(item),
                  onTap: () => onSelected(item),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(textBuilder(item)),
                      if (item == selected) const Icon(Icons.check),
                    ],
                  ),
                );
              },
            ).toList();
          },
          child: ValueListenableBuilder(
            valueListenable: _isOpenedValueNotifier,
            builder: (_, bool isExpanded, __) {
              return Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: isExpanded ? appMaterialColor : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 8.0),
                    if (selected != null)
                      Expanded(
                        child: Text(
                          textBuilder(selected as T),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    else
                      Expanded(
                        child: Text(
                          hintText,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontSize: 14.0),
                        ),
                      ),
                    const SizedBox(width: 8.0),
                    AnimatedRotation(
                      turns: isExpanded ? 0.0 : -.25,
                      duration: 300.milliseconds,
                      child: Icon(
                        Icons.expand_more,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
