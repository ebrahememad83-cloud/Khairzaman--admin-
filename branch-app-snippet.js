// ===== الصق ده في برنامج الفرع (Price-Checker) بعد تسجيل الدخول =====
// 1) "أنا متصل": نبضة كل دقيقة. من غيرها الأدمن مش هيعرف الفرع متصل ولا لأ.
// 2) سجل الدخول: سطر في السجل أول ما الفرع يفتح البرنامج.
// 3) تحديث لحظي: بدل ما الجهاز يسأل كل ربع ساعة، بيسأل عن أوامر الأدمن كل 10 ثواني.
// sb = عميل Supabase اللي برنامجك بيستخدمه، و APP_BUILD = رقم نسخة الصفحة.
async function startAdminLink(sb, APP_BUILD) {
  const beat = () => sb.rpc('touch_presence', { ver: String(APP_BUILD) }).then(() => {}, () => {});
  beat(); setInterval(beat, 60000);
  sb.rpc('log_activity', { p_kind: 'login', p_detail: 'دخل البرنامج' }).then(() => {}, () => {});
  let seen = null;
  const watch = async () => {
    const { data } = await sb.from('branch_control').select('*').maybeSingle();
    if (!data) return;
    const stamp = data.updated_at;
    if (seen !== null && stamp !== seen) applyControl(data);   // applyControl = الدالة الموجودة عندك اللي بتطبّق الرسالة/الشكل/القفل
    seen = stamp;
  };
  watch(); setInterval(watch, 10000);
}
