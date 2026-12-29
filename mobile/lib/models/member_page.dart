class Member {
  Member.fromJson(Map<String, dynamic> row)
    : id = row['id'] as int,
      name = row['fullName'] as String,
      email = row['email'] as String,
      admin = row['admin'] as bool,
      moderator = row['moderator'] as bool;
  final int id;
  final String name;
  final String email;
  final bool admin;
  final bool moderator;
}

class MemberPage {
  MemberPage.fromJson(Map<String, dynamic> row)
    : items = (row['items'] as List)
          .cast<Map<String, dynamic>>()
          .map(Member.fromJson)
          .toList(),
      hasMore = row['hasMore'] as bool;
  final List<Member> items;
  final bool hasMore;
}
