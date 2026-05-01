import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/watermark_template.dart';
import '../services/album_service.dart';
import '../services/cloud_service.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> with SingleTickerProviderStateMixin {
  List<File>? _files;
  List<Album> _albums = [];
  bool _isLoading = true;
  bool _isSelectionMode = false;
  final Set<File> _selectedFiles = {};
  String _searchQuery = '';
  bool _showAlbums = false;

  late TabController _tabController;
  final AlbumService _albumService = AlbumService();
  final CloudService _cloudService = CloudService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadImages();
    _loadAlbums();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadImages() async {
    final directory = await getExternalStorageDirectory();
    if (directory == null) {
      setState(() { _isLoading = false; });
      return;
    }

    final picturesDir = Directory('${directory.path}/WatermarkCamera');
    if (!await picturesDir.exists()) {
      setState(() { _isLoading = false; });
      return;
    }

    final files = picturesDir.listSync()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));

    setState(() {
      _files = files
          .whereType<File>()
          .where((f) => f.path.endsWith('.jpg') || f.path.endsWith('.png'))
          .toList();
      _isLoading = false;
    });
  }

  Future<void> _loadAlbums() async {
    final albums = await _albumService.getAlbums();
    setState(() {
      _albums = albums;
    });
  }

  List<File> _filteredFiles() {
    if (_files == null) return [];
    if (_searchQuery.isEmpty) return _files!;
    return _files!.where((f) {
      final name = f.path.toLowerCase();
      final date = DateFormat('yyyyMMdd').format(f.statSync().modified);
      return name.contains(_searchQuery.toLowerCase()) || date.contains(_searchQuery);
    }).toList();
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedFiles.clear();
      }
    });
  }

  void _toggleFileSelection(File file) {
    setState(() {
      if (_selectedFiles.contains(file)) {
        _selectedFiles.remove(file);
      } else {
        _selectedFiles.add(file);
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedFiles.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Photos'),
        content: Text('Delete ${_selectedFiles.length} selected photos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      for (final file in _selectedFiles) {
        await file.delete();
      }
      setState(() {
        _selectedFiles.clear();
        _isSelectionMode = false;
      });
      _loadImages();
    }
  }

  Future<void> _moveToAlbum(File file) async {
    if (_albums.isEmpty) {
      _showCreateAlbumDialog(file);
      return;
    }

    final album = await showDialog<Album>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Move to Album'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _albums.length + 1,
            itemBuilder: (context, index) {
              if (index == _albums.length) {
                return ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('Create New Album'),
                  onTap: () => Navigator.pop(ctx, null),
                );
              }
              final album = _albums[index];
              return ListTile(
                leading: const Icon(Icons.photo_album),
                title: Text(album.name),
                subtitle: Text('${album.photoPaths.length} photos'),
                onTap: () => Navigator.pop(ctx, album),
              );
            },
          ),
        ),
      ),
    );

    if (album != null) {
      await _albumService.addPhotoToAlbum(album.id, file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Moved to ${album.name}')),
      );
    } else if (_albums.isEmpty || album == null) {
      _showCreateAlbumDialog(file);
    }
  }

  void _showCreateAlbumDialog(File? file) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Album'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Album Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final album = Album(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  photoPaths: file != null ? [file.path] : [],
                );
                await _albumService.saveAlbum(album);
                await _loadAlbums();
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadToCloud() async {
    if (_selectedFiles.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cloud Backup'),
        content: Text('Upload ${_selectedFiles.length} photos to cloud?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Upload'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploading to cloud...')),
      );
      // Cloud upload implementation
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPhotosView(),
          _buildAlbumsView(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    if (_isSelectionMode) {
      return AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _toggleSelectionMode,
        ),
        title: Text('${_selectedFiles.length} selected'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            onPressed: _selectedFiles.isNotEmpty ? _uploadToCloud : null,
          ),
          IconButton(
            icon: const Icon(Icons.photo_album),
            onPressed: _selectedFiles.length == 1 ? () => _moveToAlbum(_selectedFiles.first) : null,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _selectedFiles.isNotEmpty ? _deleteSelected : null,
          ),
        ],
      );
    }

    return AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: const Text('Gallery'),
      actions: [
        IconButton(
          icon: const Icon(Icons.select_all),
          onPressed: _toggleSelectionMode,
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            _loadImages();
            _loadAlbums();
          },
        ),
      ],
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: Colors.white,
        tabs: const [
          Tab(text: 'Photos'),
          Tab(text: 'Albums'),
        ],
      ),
    );
  }

  Widget _buildPhotosView() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _filteredFiles();

    return Column(
      children: [
        _buildSearchBar(),
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState()
              : _buildGrid(filtered),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.grey[900],
      child: TextField(
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search by name or date...',
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: Colors.grey[800],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildGrid(List<File> files) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        final isSelected = _selectedFiles.contains(file);

        return GestureDetector(
          onTap: () {
            if (_isSelectionMode) {
              _toggleFileSelection(file);
            } else {
              _showImageDialog(file);
            }
          },
          onLongPress: () {
            if (!_isSelectionMode) {
              _toggleSelectionMode();
            }
            _toggleFileSelection(file);
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[800],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
              if (_isSelectionMode)
                Positioned(
                  top: 4,
                  left: 4,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? Colors.blue : Colors.black54,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                ),
              Positioned(
                right: 4,
                bottom: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    DateFormat('HH:mm').format(file.statSync().modified),
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlbumsView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => _showCreateAlbumDialog(null),
            icon: const Icon(Icons.add),
            label: const Text('Create Album'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        Expanded(
          child: _albums.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_album, size: 80, color: Colors.grey[600]),
                      const SizedBox(height: 16),
                      Text(
                        'No albums yet',
                        style: TextStyle(color: Colors.grey[400], fontSize: 18),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _albums.length,
                  itemBuilder: (context, index) {
                    final album = _albums[index];
                    return _buildAlbumCard(album);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAlbumCard(Album album) {
    return Card(
      color: Colors.grey[850],
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[700],
            borderRadius: BorderRadius.circular(8),
          ),
          child: album.coverPath.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(album.coverPath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.photo_album, color: Colors.grey),
                  ),
                )
              : const Icon(Icons.photo_album, color: Colors.grey),
        ),
        title: Text(album.name, style: const TextStyle(color: Colors.white)),
        subtitle: Text(
          '${album.photoPaths.length} photos',
          style: TextStyle(color: Colors.grey[400]),
        ),
        trailing: PopupMenuButton(
          itemBuilder: (ctx) => [
            const PopupMenuItem(value: 'rename', child: Text('Rename')),
            const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
          ],
          onSelected: (value) async {
            if (value == 'delete') {
              await _albumService.deleteAlbum(album.id);
              _loadAlbums();
            }
          },
        ),
        onTap: () {
          // Open album detail view
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library, size: 80, color: Colors.grey[600]),
          const SizedBox(height: 16),
          Text(
            'No photos yet',
            style: TextStyle(color: Colors.grey[400], fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Take a photo with watermark to see it here',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  void _showImageDialog(File file) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(file),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text('Edit', style: TextStyle(color: Colors.white)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/editor', arguments: file);
                  },
                ),
                TextButton.icon(
                  icon: const Icon(Icons.share, color: Colors.white),
                  label: const Text('Share', style: TextStyle(color: Colors.white)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _shareImage(file);
                  },
                ),
                TextButton.icon(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text('Delete', style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _deleteImage(file);
                  },
                ),
              ],
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareImage(File file) async {
    try {
      await Share.shareXFiles([XFile(file.path)], text: 'Watermark Camera Photo');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Share failed: $e')),
        );
      }
    }
  }

  Future<void> _deleteImage(File file) async {
    await file.delete();
    _loadImages();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo deleted'), backgroundColor: Colors.orange),
      );
    }
  }
}
