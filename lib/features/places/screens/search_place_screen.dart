import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/services/error_service.dart';
import 'package:overmaps/core/theme/app_breakpoints.dart';
import 'package:overmaps/core/theme/app_radius.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/core/widgets/app_empty_state.dart';
import 'package:overmaps/core/widgets/app_error_view.dart';
import 'package:overmaps/features/places/models/place.dart';
import 'package:overmaps/features/places/services/places_service.dart';
import 'package:overmaps/l10n/app_localizations.dart';

class SearchPlaceScreen extends StatefulWidget {
  final String currentPlace;
  final ValueChanged<Place> onPlaceSelected;
  final PlacesService? placesService;

  const SearchPlaceScreen({
    super.key,
    required this.currentPlace,
    required this.onPlaceSelected,
    this.placesService,
  });

  @override
  State<SearchPlaceScreen> createState() => _SearchPlaceScreenState();
}

class _SearchPlaceScreenState extends State<SearchPlaceScreen> {
  static const Duration _debounceDuration = Duration(milliseconds: 450);

  late final PlacesService _service;
  late final bool _ownsService;
  late final TextEditingController _controller;
  final FocusNode _searchFocusNode = FocusNode();

  Timer? _debounceTimer;
  int _requestId = 0;

  List<Place> _places = const [];
  bool _isLoading = false;
  bool _hasSearched = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.placesService == null;
    _service = widget.placesService ?? PlacesService();
    _controller = TextEditingController(text: widget.currentPlace);
    _controller.addListener(_onControllerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.currentPlace.trim().length >= 3) {
        _performSearch(widget.currentPlace);
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _searchFocusNode.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();

    if (trimmed.length < 3) {
      // Invalidate any in-flight request for a previous longer query.
      _requestId++;
      setState(() {
        _places = const [];
        _isLoading = false;
        _hasSearched = false;
        _error = null;
      });
      return;
    }

    _debounceTimer = Timer(_debounceDuration, () {
      _performSearch(trimmed);
    });
  }

  Future<void> _performSearch(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 3) return;

    final localeName = AppLocalizations.of(context)!.localeName;
    final currentRequestId = ++_requestId;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await _service.searchPlaces(query, localeName);
      if (!mounted || currentRequestId != _requestId) return;
      setState(() {
        _places = results;
        _isLoading = false;
        _hasSearched = true;
      });
    } catch (error) {
      if (!mounted || currentRequestId != _requestId) return;
      setState(() {
        _places = const [];
        _isLoading = false;
        _hasSearched = true;
        _error = error;
      });
    }
  }

  void _clearQuery() {
    _debounceTimer?.cancel();
    _controller.clear();
    _onQueryChanged('');
    _searchFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Overmaps'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: Column(
            children: [
              Padding(
                padding: AppSpacing.edgeInsetsAllLg,
                child: TextField(
                  controller: _controller,
                  focusNode: _searchFocusNode,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: loc.findPlace,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            constraints: const BoxConstraints(
                              minWidth: AppSpacing.xxxl,
                              minHeight: AppSpacing.xxxl,
                            ),
                            tooltip:
                                MaterialLocalizations.of(context)
                                    .closeButtonTooltip,
                            icon: const Icon(Icons.clear),
                            onPressed: _clearQuery,
                          )
                        : null,
                    border: const OutlineInputBorder(
                      borderRadius: AppRadius.borderSm,
                    ),
                  ),
                  onChanged: _onQueryChanged,
                  onSubmitted: (text) {
                    _debounceTimer?.cancel();
                    _performSearch(text);
                  },
                ),
              ),
              Expanded(child: _buildBody(context, loc)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations loc) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoading) {
      return Center(
        child: Semantics(
          liveRegion: true,
          child: CircularProgressIndicator(
            semanticsLabel: loc.findPlace,
          ),
        ),
      );
    }

    if (_error != null) {
      final isNetwork = ErrorService.isNetworkError(_error);
      return AppErrorView(
        icon: isNetwork ? Icons.wifi_off : Icons.error_outline_rounded,
        title: loc.errorSearchPlaces,
        message: isNetwork ? loc.networkErrorMessage : loc.errorMessageGeneric,
        retryLabel: loc.retry,
        onRetry: () => _performSearch(_controller.text),
      );
    }

    if (!_hasSearched || _controller.text.trim().length < 3) {
      return AppEmptyState(
        icon: Icons.travel_explore,
        title: loc.findPlace,
        message: loc.searchMinCharsHint,
      );
    }

    if (_places.isEmpty) {
      return AppEmptyState(
        icon: Icons.search_off,
        title: loc.emptySearchTitle,
        message: loc.emptySearchMessage,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      itemCount: _places.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final place = _places[index];
        final showSubtitle =
            place.displayName.isNotEmpty && place.displayName != place.name;

        return ListTile(
          contentPadding: AppSpacing.edgeInsetsHLg,
          leading: Icon(
            Icons.location_on_outlined,
            color: colorScheme.primary,
          ),
          title: Text(
            place.name,
            style: theme.textTheme.bodyLarge,
          ),
          subtitle: showSubtitle
              ? Text(
                  place.displayName,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          onTap: () => widget.onPlaceSelected(place),
        );
      },
    );
  }
}
