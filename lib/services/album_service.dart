import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/watermark_template.dart';

class AlbumService {
  static const String _albumsKey = 'watermark_albums';

  Future<List<Album>> getAlbums() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_albumsKey);
    if (jsonStr == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonStr);
      return jsonList.map((e) => Album.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAlbum(Album album) async {
    final albums = await getAlbums();
    final index = albums.indexWhere((a) => a.id == album.id);
    if (index >= 0) {
      albums[index] = album;
    } else {
      albums.add(album);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _albumsKey,
      json.encode(albums.map((a) => a.toJson()).toList()),
    );
  }

  Future<void> deleteAlbum(String albumId) async {
    final albums = await getAlbums();
    albums.removeWhere((a) => a.id == albumId);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _albumsKey,
      json.encode(albums.map((a) => a.toJson()).toList()),
    );
  }

  Future<void> addPhotoToAlbum(String albumId, String photoPath) async {
    final albums = await getAlbums();
    final index = albums.indexWhere((a) => a.id == albumId);
    if (index >= 0) {
      final album = albums[index];
      final updatedPaths = List<String>.from(album.photoPaths)..add(photoPath);
      albums[index] = Album(
        id: album.id,
        name: album.name,
        coverPath: album.coverPath.isEmpty ? photoPath : album.coverPath,
        photoPaths: updatedPaths,
        createdAt: album.createdAt,
      );
      await saveAlbum(albums[index]);
    }
  }

  Future<void> removePhotoFromAlbum(String albumId, String photoPath) async {
    final albums = await getAlbums();
    final index = albums.indexWhere((a) => a.id == albumId);
    if (index >= 0) {
      final album = albums[index];
      final updatedPaths = List<String>.from(album.photoPaths)..remove(photoPath);
      albums[index] = Album(
        id: album.id,
        name: album.name,
        coverPath: updatedPaths.isNotEmpty ? updatedPaths.first : '',
        photoPaths: updatedPaths,
        createdAt: album.createdAt,
      );
      await saveAlbum(albums[index]);
    }
  }

  Future<Album?> getAlbumById(String albumId) async {
    final albums = await getAlbums();
    try {
      return albums.firstWhere((a) => a.id == albumId);
    } catch (_) {
      return null;
    }
  }
}
