# Poppy’s Bedtime

[Tarayıcıda oyna](https://elanurcangel.itch.io/poppys-bedtime) · [PFG Platform Games](https://itch.io/jam/pfg-platform-games)

Poppy ayıcıklarına sarılmadan uyuyamıyor. Beş rüyaya dağılan 41 ayıcığı bul, engelleri aş ve her bölümün sonunda yatağa ulaş. Bu tek oyunculu 2D platform oyununda, ayıcık eksikse yatak sallanır ve kaç tane kaldığını gösteren bir uyarı çıkar.

![Rüyaya Giriş bölümünde ilk ayıcık ve dikenler](docs/1.png)

## Nasıl oynanır?

| Tuş | İşlev |
| --- | --- |
| A / D veya ← / → | Yürü |
| Boşluk, W veya ↑ | Zıpla. Çift zıplamak için havada tekrar bas. |
| R | Kontrol noktasını sil ve bölüme baştan başla |
| Esc veya P | Duraklat |
| M | Sesi aç veya kapat |

Üçüncü bölümden itibaren gece lambalarını yak. Düştüğünde son lambaya kadar topladığın ayıcıklar sende kalır. Göz tuzağının irisi kızardığında kapanmak üzeredir. Geçmek için tekrar açılmasını bekle.

| Rüya | Ayıcık |
| --- | ---: |
| Rüyaya Giriş | 8 |
| Rüyanın Derinlikleri | 7 |
| Gerçeküstü Dünya | 8 |
| Kâbus | 8 |
| Uyanışa Doğru | 10 |

![Gerçeküstü Dünya](docs/3.png)
![Kâbus](docs/4.png)

## Kurulum ve çalıştırma

1. [Godot 4.7.2 Standard](https://godotengine.org/download/archive/4.7.2-stable/) sürümünü kur.
2. Depoyu klonla veya **Code → Download ZIP** ile indirip arşivi aç.
3. Godot proje yöneticisinde **Import** ile kökteki `project.godot` dosyasını seç. Kaynakların ilk içe aktarımı tamamlanana kadar bekle.
4. **F5** ile ana menüyü aç. Yeni oyunda **Uykuya Dal** seçeneği açılış sahnesini başlatır.

Web için aynı sürümün dışa aktarma şablonlarını kur. **Project → Export → Add → Web** ile tek iş parçacıklı, Adaptive boyutlandırmalı sürümü boş bir klasöre `index.html` adıyla aktar. Dosyaları HTTP üzerinden sun. Web sürümü Compatibility ve WebGL 2 kullanır.

## Proje yapısı

- `Scenes/Levels` beş bölümün yerleşimini, `Scenes/Platforms` ve `Scenes/Traps` etkileşimli parçaları içerir.
- `Scenes/Cinematics` açılış ve finali, `Scenes/UI` oyun ekranlarını içerir.
- `Scripts/player.gd` hareketi, `GameManager.gd` ilerlemeyi ve en iyi süreleri, `AudioManager.gd` müzik geçişlerini yönetir.
- `Assets/Dream` çizimleri, `Assets/Sound` müzik ve efektleri barındırır.

## Kaynaklar ve krediler

- Oyun tasarımı, Poppy’nin temel çizimi ve geliştirme — Elanur Cangel. Görsel, kod, ses ve metin üretiminde yapay zekâ desteği kullanıldı. Kullanılan araçlar arasında ChatGPT ve Claude yer alır. Karakter animasyonlarında ChatGPT desteğinden yararlanıldı.
- Başlangıç projesi — Games2Play Studios, 2D Platformer Starter Kit. Leon Oscar Kidando © 2022, [MIT lisansı](LICENSE). Lisans dosyası başlangıç kitine aittir.
- Godot Engine 4.7.2, GDScript, AnimationPlayer — [Godot lisansı](https://godotengine.org/license/).
- Yazı tipleri — [M PLUS Rounded 1c](Assets/Fonts/MPLUSRounded/OFL.txt) (SIL OFL 1.1), [Star Choco](https://www.dafont.com/star-choco.font) (Khurasan, ücretsiz kullanım).
- Ses — Bu oyun için sentezlenen altı müzik parçası ve dream_ efektleri. Başlangıç kitindeki ses efektleri için Gdfxr kullanıldı.
