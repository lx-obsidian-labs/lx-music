class AppUser {
  final String id;
  final String email;
  final String username;
  final String displayName;
  final String bio;
  final String? avatarPath;
  final bool isArtist;
  final DateTime createdAt;
  AppUser({required this.id, required this.email, required this.username, required this.displayName, this.bio='', this.avatarPath, this.isArtist=false, required this.createdAt});
  Map<String, Object?> toMap() => {'id':id,'email':email,'username':username,'display_name':displayName,'bio':bio,'avatar_path':avatarPath,'is_artist':isArtist?1:0,'created_at':createdAt.toIso8601String()};
  static AppUser fromMap(Map<String,Object?> m) => AppUser(id:m['id'] as String,email:m['email'] as String,username:m['username'] as String,displayName:(m['display_name'] as String?)??'',bio:(m['bio'] as String?)??'',avatarPath:m['avatar_path'] as String?,isArtist:(m['is_artist'] as int? ?? 0)==1,createdAt:DateTime.parse(m['created_at'] as String));
}

class Track {
  final String id;
  final String ownerUserId;
  final String artistName;
  final String artistProfileId;
  final String title;
  final String? genre;
  final String? description;
  final String filePath;
  final String? artworkPath;
  final int durationMs;
  final String fingerprint;
  final String status; // pending/approved/rejected/flagged/published
  final String ownershipDeclaration;
  final DateTime createdAt;
  final int plays;
  Track({required this.id,required this.ownerUserId,required this.artistName,required this.artistProfileId,required this.title,this.genre,this.description,required this.filePath,this.artworkPath,required this.durationMs,required this.fingerprint,required this.status,required this.ownershipDeclaration,required this.createdAt,this.plays=0});
  Map<String,Object?> toMap()=>{'id':id,'owner_user_id':ownerUserId,'artist_name':artistName,'artist_profile_id':artistProfileId,'title':title,'genre':genre,'description':description,'file_path':filePath,'artwork_path':artworkPath,'duration_ms':durationMs,'fingerprint':fingerprint,'status':status,'ownership_declaration':ownershipDeclaration,'created_at':createdAt.toIso8601String(),'plays':plays};
  static Track fromMap(Map<String,Object?> m)=>Track(id:m['id'] as String,ownerUserId:m['owner_user_id'] as String,artistName:m['artist_name'] as String,artistProfileId:m['artist_profile_id'] as String,title:m['title'] as String,genre:m['genre'] as String?,description:m['description'] as String?,filePath:m['file_path'] as String,artworkPath:m['artwork_path'] as String?,durationMs:(m['duration_ms'] as int?)??0,fingerprint:m['fingerprint'] as String,status:m['status'] as String,ownershipDeclaration:(m['ownership_declaration'] as String?)??'',createdAt:DateTime.parse(m['created_at'] as String),plays:(m['plays'] as int?)??0);
}

class Comment {
  final String id; final String trackId; final String userId; final String username; final String text; final DateTime createdAt;
  Comment({required this.id,required this.trackId,required this.userId,required this.username,required this.text,required this.createdAt});
  Map<String,Object?> toMap()=>{'id':id,'track_id':trackId,'user_id':userId,'username':username,'text':text,'created_at':createdAt.toIso8601String()};
  static Comment fromMap(Map<String,Object?> m)=>Comment(id:m['id'] as String,trackId:m['track_id'] as String,userId:m['user_id'] as String,username:m['username'] as String,text:m['text'] as String,createdAt:DateTime.parse(m['created_at'] as String));
}
