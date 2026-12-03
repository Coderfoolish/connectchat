// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Message _$MessageFromJson(Map<String, dynamic> json) => _Message(
  clientId: json['clientId'] as String,
  author: json['author'] as String,
  body: json['body'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  serverId: (json['serverId'] as num?)?.toInt(),
);

Map<String, dynamic> _$MessageToJson(_Message instance) => <String, dynamic>{
  'clientId': instance.clientId,
  'author': instance.author,
  'body': instance.body,
  'createdAt': instance.createdAt.toIso8601String(),
  'serverId': instance.serverId,
};
