# BAKU LIFE SIMULATOR — SHADOWS OF BAKU

Godot 4 üçün mobil 3D oyun prototipi. Hədəf cihaz: Samsung Galaxy Tab A7 Lite (4 GB RAM). Renderer: Compatibility / OpenGL ES.

## Layihəni açmaq
1. Kompüterdə Godot 4.3 və ya daha yeni Godot 4.x quraşdırın.
2. Godot Project Manager-də **Import** seçin.
3. Bu qovluqdakı `project.godot` faylını göstərin.
4. Layihəni açıb **Run** düyməsini basın.

## İdarəetmə
- Android: sol virtual joystick, sağda QAÇ / TULLAN / QARŞILIQLI ƏLAQƏ.
- Kompüter: WASD, Shift, Space, E.
- Yuxarı sağdakı pauza düyməsi menyuya və parametrlərə aparır.

## Bu yenilənmiş prototipdə
- Yeni ana menyu: BAKU LIFE SIMULATOR — SHADOWS OF BAKU.
- Kamal, Rəşad və Muradın sadə 3D təqdimat personajları.
- Parametrlərdə Azərbaycan, ingilis, türk və rus menyu/altyazı dili.
- Danışıq mətnləri Azərbaycan dilində saxlanılır; seçilmiş dil yalnız altyazıya tətbiq edilir.
- Dialoq zamanı yalnız danışan personajın ağzı altyazının görünmə müddətində açılıb-bağlanır; başını tərpədir, əl jestləri və qaş hərəkətləri edir. Söhbət növbə ilə Kamal və Rəşad arasında keçir.
- Aşağı / orta / yüksək qrafika parametri. Yüksək rejim kölgələri aktivləşdirir və zəif cihazda FPS-i sala bilər.
- Personaj, binalar, ağac gövdələri və NPC-lər üçün fiziki toqquşma formaları.
- Daha az sayda seçilmiş obyekt: bir mini-market, bir bərbər və bir avtomobil qarajı nümunəsi.
- Mobil joystick, qaçış, tullanma, dialoq və pauza idarəetməsi.

## Android APK çıxarmaq
1. Godot Editor-da Android Export Templates quraşdırın.
2. Editor Settings -> Export -> Android bölməsində Android SDK və JDK yollarını qurun.
3. Project -> Export -> Add... -> Android seçin.
4. Package/Unique Name sahəsinə `com.example.bakulife` yazın.
5. Export Project ilə APK yaradın. İlk sınaq üçün Debug APK seçin.

## Vacib məhdudiyyətlər
Bu versiya tam oyun deyil, genişləndirilən prototipdir. Hazırda real səs yazıları/TTS yoxdur: ağız animasiyası altyazının vaxtına uyğun vizual sinxronlaşır, lakin bu, audio ilə həqiqi lip-sync deyil. Danışıq üçün Azərbaycan dilində səs yazıları ayrıca əlavə edilməlidir. Real Bakı xəritəsi, işlək avtomobil idarəetməsi, mağaza interyerləri, tam missiya sistemi, NPC gündəlik AI-si və real həyat səviyyəli yumşaq bədən fizikası hələ daxil edilməyib. Toqquşmalar Godot-un fizika mühərrikinin sadə collider-ləri ilə işləyir.

Galaxy Tab A7 Lite 4 GB RAM üçün Compatibility renderer və yüngül səhnə seçilib. 30 FPS hədəfdir, zəmanət deyil; APK-ni cihazda yoxlamaq lazımdır. Yüksək qrafika rejimi performansı azalda bilər.

## V4 — Azərbaycan dilində personaj səsləri

Dialoq zamanı oyun cihazın mətn-səsə (TTS) mühərrikindən istifadə edərək Azərbaycan dilində səs yaratmağa çalışır. Kamal, Rəşad və Murad üçün fərqli səs profilləri (ton və danışıq tempi) qurulub. Menyu və altyazı dili dəyişsə də, danışıq mətni Azərbaycan dilində qalır.

**Vacib məhdudiyyət:** Səsin təbii və səlis səslənməsi Android cihazında quraşdırılmış TTS mühərrikindən və Azərbaycan dili səsinin mövcudluğundan asılıdır. Əgər cihazda Azərbaycan dili səsi yoxdursa və ya Godot-un Android TTS dəstəyi həmin quruluşda əlçatan deyilsə, personaj səsləri eşidilməyə bilər. Bu versiyada ayrıca peşəkar aktyor səs yazıları daxil deyil. Real, hər personaja məxsus səs üçün sonradan Azərbaycan dilində səs yazıları əlavə etmək lazımdır.

Android-də yoxlama: cihazın mətn-səs (Text-to-speech output) parametrlərində Azərbaycan dili səsinin olub-olmadığını yoxlayın. Sonra APK-ni real cihazda test edin.


## V5 — oyun rejimləri, pul, metro və şəhər sakinləri

- Oyuna başla seçildikdən sonra Hekayə Modu və Sərbəst Mod seçimi.
- Hər yeni oyun $100 başlanğıc pulu ilə başlayır.
- Dünyada 5 pul tapıntısı: $5, $10, $15, $20 və $50. Üstünə gedəndə toplanır.
- Metro stansiyası, BakıKart terminalı və hərəkət edən 3 vaqonlu qatar prototipi.
- Metro stansiyasının yaxınlığında terminal menyusunu açmaq; $5 oyun pulu ilə BakıKart-a 5 AZN yükləmək və platformanın yaxınlığında 0.50 AZN gediş haqqı ilə növbəti dayanacaq zonasına keçmək.
- Şəhərdə 6 hərəkət edən sakin NPC prototipi.
- Pul və BakıKart balansı HUD-da göstərilir.

## V5 məhdudiyyətləri

Metro xətti və stansiya hələ prototip səviyyəsindədir, real Bakı metro xəritəsi deyil. Qatar görünən şəkildə hərəkət edir, lakin vaqona fiziki minmə/oturma animasiyası yoxdur; ödənişdən sonra oyunçu növbəti dayanacaq zonasına keçirilir. NPC-lər sadə sahədə gəzişir, mürəkkəb gündəlik süni intellekt deyil. Sürülə bilən avtomobil, işlək mağaza interyeri/alış-veriş, tam missiya axını, taksi və real Bakı xəritəsi hələ əlavə edilməyib.
