import 'package:flutter_template/core/network/network.dart';
import 'package:flutter_template/features/household/data/household.dart';
import 'package:flutter_template/features/household/data/household_member.dart';
import 'package:flutter_template/features/household/data/household_repository.dart';
import 'package:flutter_template/features/household/data/join_request.dart';

/// Fake für Provider- und Widget-Tests. Hält eine veränderbare Liste und
/// protokolliert jeden Aufruf. [error], wenn gesetzt, wird von jeder Methode
/// geworfen statt die Liste zu verändern.
class FakeHouseholdRepository implements HouseholdRepository {
  FakeHouseholdRepository({
    List<Household>? households,
    Map<String, List<HouseholdMember>>? members,
    Map<String, List<JoinRequest>>? requests,
    Map<String, String>? codes,
    this.error,
    this.membersError,
  }) : households = households ?? [],
       membersByHousehold = members ?? {},
       requests = requests ?? {},
       codes = codes ?? {};

  List<Household> households;
  Map<String, List<HouseholdMember>> membersByHousehold;
  Map<String, List<JoinRequest>> requests;
  Map<String, String> codes;
  Object? error;

  /// Wirft nur in [members], damit der Ladefehler der Mitgliederliste
  /// getrennt vom Rest testbar ist.
  Object? membersError;
  final List<String> calls = [];

  @override
  Future<List<Household>> list() async {
    calls.add('list');
    if (error != null) throw error!;
    return households;
  }

  @override
  Future<void> create(String name, HouseholdJoinMode joinMode) async {
    calls.add('create:$name');
    if (error != null) throw error!;
    households = [
      ...households,
      Household(
        id: 'new-${households.length}',
        name: name,
        joinMode: joinMode,
        memberCount: 1,
        myStatus: MembershipStatus.owner,
      ),
    ];
  }

  @override
  Future<void> join(String householdId) async {
    calls.add('join:$householdId');
    if (error != null) throw error!;
    households = [
      for (final h in households)
        if (h.id == householdId)
          Household(
            id: h.id,
            name: h.name,
            joinMode: h.joinMode,
            memberCount: h.memberCount + 1,
            myStatus: MembershipStatus.member,
          )
        else
          h,
    ];
  }

  @override
  Future<void> request(String householdId) async {
    calls.add('request:$householdId');
    if (error != null) throw error!;
    households = [
      for (final h in households)
        if (h.id == householdId)
          Household(
            id: h.id,
            name: h.name,
            joinMode: h.joinMode,
            memberCount: h.memberCount,
            myStatus: MembershipStatus.pending,
          )
        else
          h,
    ];
  }

  @override
  Future<void> leave(String householdId) async {
    calls.add('leave:$householdId');
    if (error != null) throw error!;
    households = [
      for (final h in households)
        if (h.id == householdId)
          Household(
            id: h.id,
            name: h.name,
            joinMode: h.joinMode,
            memberCount: h.memberCount - 1,
            myStatus: MembershipStatus.none,
          )
        else
          h,
    ];
  }

  @override
  Future<String> joinByCode(String code) async {
    calls.add('joinByCode:$code');
    if (error != null) throw error!;
    String? hid;
    for (final entry in codes.entries) {
      if (entry.value == code) {
        hid = entry.key;
        break;
      }
    }
    if (hid == null) {
      throw const ValidationException('invalid_code');
    }
    households = [
      for (final h in households)
        if (h.id == hid)
          Household(
            id: h.id,
            name: h.name,
            joinMode: h.joinMode,
            memberCount: h.memberCount + 1,
            myStatus: MembershipStatus.member,
          )
        else
          h,
    ];
    return hid;
  }

  @override
  Future<String?> myCode(String hid) async {
    calls.add('myCode:$hid');
    if (error != null) throw error!;
    return codes[hid];
  }

  @override
  Future<String> regenerateCode(String hid) async {
    calls.add('regenerateCode:$hid');
    if (error != null) throw error!;
    final newCode = 'NEWCODE${codes.length}';
    codes = {...codes, hid: newCode};
    return newCode;
  }

  @override
  Future<List<HouseholdMember>> members(String hid) async {
    calls.add('members:$hid');
    if (membersError != null) throw membersError!;
    if (error != null) throw error!;
    return membersByHousehold[hid] ?? [];
  }

  @override
  Future<void> removeMember(String hid, String userId) async {
    calls.add('removeMember:$hid:$userId');
    if (error != null) throw error!;
    membersByHousehold = {
      ...membersByHousehold,
      hid: [
        for (final m in membersByHousehold[hid] ?? [])
          if (m.userId != userId) m,
      ],
    };
  }

  @override
  Future<List<JoinRequest>> pendingRequests(String hid) async {
    calls.add('pendingRequests:$hid');
    if (error != null) throw error!;
    return requests[hid] ?? [];
  }

  @override
  Future<void> approve(String requestId) async {
    calls.add('approve:$requestId');
    if (error != null) throw error!;
    for (final entry in requests.entries) {
      final hasMatch = entry.value.any((r) => r.id == requestId);
      if (!hasMatch) continue;
      requests = {
        ...requests,
        entry.key: [
          for (final r in entry.value)
            if (r.id != requestId) r,
        ],
      };
      households = [
        for (final h in households)
          if (h.id == entry.key)
            Household(
              id: h.id,
              name: h.name,
              joinMode: h.joinMode,
              memberCount: h.memberCount + 1,
              myStatus: h.myStatus,
            )
          else
            h,
      ];
      break;
    }
  }

  @override
  Future<void> reject(String requestId) async {
    calls.add('reject:$requestId');
    if (error != null) throw error!;
    for (final entry in requests.entries) {
      requests = {
        ...requests,
        entry.key: [
          for (final r in entry.value)
            if (r.id != requestId) r,
        ],
      };
    }
  }

  @override
  Future<void> withdrawRequest(String hid) async {
    calls.add('withdrawRequest:$hid');
    if (error != null) throw error!;
    households = [
      for (final h in households)
        if (h.id == hid)
          Household(
            id: h.id,
            name: h.name,
            joinMode: h.joinMode,
            memberCount: h.memberCount,
            myStatus: MembershipStatus.none,
          )
        else
          h,
    ];
  }
}
