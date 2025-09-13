import 'package:hive/hive.dart';


class VideoItem {
final String id;
final String path; // asset path or file path
final bool isAsset;
int likes;
int views;
bool isLiked;


VideoItem({
required this.id,
required this.path,
this.isAsset = false,
this.likes = 0,
this.views = 0,
this.isLiked = false,
});
}


class VideoItemAdapter extends TypeAdapter<VideoItem> {
@override
final int typeId = 0;


@override
VideoItem read(BinaryReader reader) {
final id = reader.readString();
final path = reader.readString();
final isAsset = reader.readBool();
final likes = reader.readInt();
final views = reader.readInt();
final isLiked = reader.readBool();
return VideoItem(id: id, path: path, isAsset: isAsset, likes: likes, views: views, isLiked: isLiked);
}


@override
void write(BinaryWriter writer, VideoItem obj) {
writer.writeString(obj.id);
writer.writeString(obj.path);
writer.writeBool(obj.isAsset);
writer.writeInt(obj.likes);
writer.writeInt(obj.views);
writer.writeBool(obj.isLiked);
}
}