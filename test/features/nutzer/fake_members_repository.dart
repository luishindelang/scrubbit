import 'package:scrubbit/features/nutzer/data/members_repository.dart';
import 'package:scrubbit/features/nutzer/domain/member.dart';

const alex = Member(userId: 'u1', name: 'alex', farbe: 'ffc342');
const bea = Member(userId: 'u2', name: 'Bea', farbe: '4ac087', icon: '🐱');
const cem = Member(userId: 'u3', name: 'Cem', farbe: '2596c7');

class FakeMembersRepository implements MembersRepository {
  FakeMembersRepository({
    this.members = const [alex, bea, cem],
    this.listError,
    this.saveError,
  });

  final List<Member> members;
  final Object? listError;
  final Object? saveError;

  final listed = <String>[];
  final saved = <(String, List<Member>)>[];

  @override
  Future<List<Member>> list(String householdId) async {
    listed.add(householdId);
    if (listError case final e?) throw e;
    return [...members];
  }

  @override
  Future<void> save(String householdId, List<Member> members) async {
    if (saveError case final e?) throw e;
    saved.add((householdId, [...members]));
  }
}
