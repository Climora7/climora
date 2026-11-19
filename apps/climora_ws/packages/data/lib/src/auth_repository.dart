import 'package:data/src/models/membership.dart';
import 'package:data/src/models/my_account_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  /// طلب واحد بالأعمدة المطلوبة فقط، والعيادة مضمَّنة (بلا N+1).
  /// ملاحظة: اسم العلاقة memberships_clinic_fk مأخوذ من قاعدة البيانات
  /// ولم يُختبر بعد على بيانات حقيقية (لا توجد memberships الآن).
  Future<List<Membership>> fetchMemberships() async {
    final rows = await _client
        .from('memberships')
        .select(
          'id,user_id,org_id,clinic_id,role,is_active,'
          'clinic:clinics!memberships_clinic_fk(id,org_id,name,room_label,specialty_pack_id,is_active)',
        )
        .eq('is_active', true);
    return [
      for (final r in rows) Membership.fromJson(r),
    ];
  }

  /// حالة حسابي (نشط/موقوف). تُستدعى لما ترجع memberships فاضية، لتمييز الإيقاف عن غياب العضوية.
  Future<MyAccountStatus?> myAccountStatus() async =>
      MyAccountStatus.fromRpc(await _client.rpc('my_account_status'));
}
