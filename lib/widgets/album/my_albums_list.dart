import 'package:frontend/app.dart';

class MyAlbumsList extends StatefulWidget {
  final int? limit;
  const MyAlbumsList({super.key, this.limit});

  @override
  State<MyAlbumsList> createState() => MyAlbumsListState();
}

class MyAlbumsListState extends State<MyAlbumsList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh();
    });
  }

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    final auth = context.read<AuthController>();
    if (auth.token != null) {
      await context.read<UploadController>().fetchMyAlbums(auth.token!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<UploadController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "My Albums",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (controller.myAlbums.isEmpty &&
            (controller.loadingAlbums || !controller.hasLoadedMyAlbums))
          const AppSkeletonShimmer(
            child: Column(
              children: [
                SkeletonTrackRow(),
                SkeletonTrackRow(),
                SkeletonTrackRow(),
              ],
            ),
          )
        else if (controller.myAlbums.isEmpty && controller.albumsError != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              child: Column(
                children: [
                  Text(
                    controller.albumsError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  TextButton(
                    onPressed: _refresh,
                    child: Text(context.tr('retry', fallback: 'Retry')),
                  ),
                ],
              ),
            ),
          )
        else if (controller.myAlbums.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                "No albums yet. Create your first album!",
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          )
        else
          Column(
            children: [
              if (controller.albumsError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.albumsError!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      TextButton(
                        onPressed: _refresh,
                        child: Text(context.tr('retry', fallback: 'Retry')),
                      ),
                    ],
                  ),
                ),
              ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.limit != null
                ? (controller.myAlbums.length > widget.limit!
                    ? widget.limit!
                    : controller.myAlbums.length)
                : controller.myAlbums.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final album = controller.myAlbums[index];
              final auth = context.read<AuthController>();
              final artistDisplay = getArtistDisplay(
                album['artist_name'],
                album['user'] ?? album['username'] ?? auth.username,
              );

              return InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.albumDetails,
                    arguments: {'id': album['id']},
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: AppNetworkImage(
                          url: album['cover_url']?.toString(),
                          fit: BoxFit.cover,
                          placeholderIcon: Icons.album,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SlidingText(
                              text: album['title'] ?? 'Untitled',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SlidingText(
                              text: artistDisplay,
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              (album['status']?.toString().toLowerCase() == 'processing'
                                      ? Colors.orange
                                      : Colors.green)
                                  .withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          album['status'] ?? "published",
                          style: TextStyle(
                            color:
                                album['status']?.toString().toLowerCase() == 'processing'
                                    ? Colors.orange
                                    : const Color(0xFF4CAF50),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (val) async {
                          if (val == 'edit') {
                            final res = await Navigator.pushNamed(
                              context,
                              AppRoutes.albumForm,
                              arguments: {'album': album},
                            );
                            if (res == true) _refresh();
                          } else if (val == 'delete') {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Delete Album"),
                                content: Text("Delete '${album['title']}'?"),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text("Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              final auth = context.read<AuthController>();
                              if (auth.token != null) {
                                final success = await context
                                    .read<UploadController>()
                                    .deleteAlbum(album['id'], auth.token!);
                                if (success) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Deleted '${album['title']}'")),
                                  );
                                }
                              }
                            }
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 18),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, size: 18, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
            ],
          ),
      ],
    );
  }
}
