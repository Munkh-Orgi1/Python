# Posture Corrector — Upright Go 2 Clone

Утсаа цээжний халаасанд эсвэл нурууны бүсэнд байрлуулаад posture-аа хянуулах Flutter app. Upright Go 2 төхөөрөмжийн үндсэн боломжуудыг утасны өөрийн accelerometer ашиглан хуулбарласан.

## Боломжууд

- **Калибровк** — зөв байрлалаа 5 секундын countdown-оор тогтооно
- **Training Mode** — муу posture-д vibration анхааруулга
- **Tracking Mode** — vibration-гүй чимээгүй хяналт
- **Real-time gauge** — одоогийн тилт өнцгийг харуулах градус + өнгөт мэдрэгч
- **Statistics** — өдрийн / 7 хоногийн график (fl_chart), сайн/муу хугацаа, анхааруулгын тоо
- **Settings** — мэдрэг чанар (5–30°), saatал (1–15 сек), vibration хүч (100–1500 мс)
- **Persistence** — SharedPreferences-ээр түүх+тохиргоог хадгалах

## Хэрхэн ажилладаг вэ

1. Утасны 3-тэнхлэгийн accelerometer-ийн уншилтыг low-pass filter-ээр шүүнэ
2. Калибровкын үед таны "сайн posture" дахь gravity vector-ыг хадгална
3. Real-time-д энэ baseline vector-той одоогийн vector-ын **dot product**-оос градус өнцгийг бодно
4. Хэрвээ өнцөг threshold-оос хэтэрвэл `bad` гэж тэмдэглэх — `alertDelaySeconds` хугацаанд тогтвортой `bad` бол `Vibration.vibrate()` дуудна

## Setup

```bash
cd posture_app
flutter pub get
flutter run
```

### Шаардагдах эрх (Android)

`android/app/src/main/AndroidManifest.xml`-д:

```xml
<uses-permission android:name="android.permission.VIBRATE"/>
```

iOS-д тусгай permission шаардлагагүй (sensor + vibration default).

## Бүтэц

```
lib/
├── main.dart                       # Entry, theme
├── models/
│   ├── app_settings.dart           # Хэрэглэгчийн тохиргоо
│   └── posture_session.dart        # 1 өдрийн statistics
├── services/
│   ├── posture_detector.dart       # Sensor + tilt math + vibration
│   └── storage_service.dart        # SharedPreferences wrapper
├── screens/
│   ├── home_screen.dart            # Dashboard + gauge + start/stop
│   ├── calibration_screen.dart     # Countdown + baseline capture
│   ├── settings_screen.dart        # Mode + sliders
│   └── stats_screen.dart           # 7 хоногийн график + өдрийн жагсаалт
└── widgets/
    └── posture_gauge.dart          # Custom-painted dial
```

## Хэрэглэх заавар

1. App-аа нээх → **Settings** → дэглэлээ сонгох
2. **Калибровк** хийх — нуруугаа цэхэлж 5 сек хөдөлгөөнгүй байна
3. Утсаа цээжний халаас / нурууны бүсэнд байрлуулна
4. **START SESSION** дарна
5. Slouch хийвэл vibration анхааруулга өгнө (Training Mode-д)
6. **Statistics** руу орж явц, хандлагаа харна
