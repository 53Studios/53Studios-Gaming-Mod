# 53Studios Gaming Mod

Claude Code ile oyun geliştirmek için beş açık kaynak aracı **tek komutla** kurar ve ayarlarını hazır yapar.

*One command that installs and configures five open-source tools for making games with Claude Code on Windows. [English below](#english).*

## Kurulum

PowerShell'i aç, bunu yapıştır, Enter'a bas:

```powershell
irm https://raw.githubusercontent.com/53Studios/53Studios-Gaming-Mod/main/install.ps1 | iex
```

Ya da **Code → Download ZIP** ile indir, klasöre çıkar ve `KUR.bat` dosyasına çift tıkla.

Kurulum yaklaşık 10-15 dakika sürer. Bitince yeni bir Claude Code oturumu aç ve yapmak istediğin oyunu anlat.

**Gerekenler:** Windows 10/11 ve [Claude Code](https://claude.com/claude-code). Git, Node.js veya Python eksikse kurulum bunları winget ile kurmayı dener, bu sırada Windows onay isteyebilir.

## İçinde ne var?

| Araç | Ne işe yarar | Lisans |
|---|---|---|
| [OmniRoute](https://github.com/cheaper-inference/OmniRoute) | Yapay zekâ sağlayıcılarını tek adreste toplar, birinin limiti dolunca diğerine geçer | MIT |
| [graphify](https://github.com/Graphify-Labs/graphify) | Kodun haritasını çıkarır, Claude daha az dosya okur | Apache-2.0 |
| [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) | Unity, Unreal, Godot, Roblox ve diğer motorlar için oyun geliştirme becerileri | Apache-2.0 |
| [superpowers](https://github.com/obra/superpowers) | Planlama, test ve hata ayıklama yöntemleri | MIT |
| [FreeLLMAPI](https://github.com/tashfeenahmed/freellmapi) | Ücretsiz model sağlayıcılarını tek API'de toplar | MIT |

## Hazır gelen ayarlar

- OmniRoute ve FreeLLMAPI Windows ile birlikte açılır.
- OmniRoute yalnızca senin bilgisayarından erişilebilir (`127.0.0.1`). Kendi varsayılanı tüm ağa açıktır.
- OmniRoute'a hesap istemeyen bir sağlayıcı (AI Horde) eklenir.
- `~/.claude/CLAUDE.md` dosyasına, araçların kendiliğinden kullanılması için kısa bir kural bloğu eklenir. Dosyadaki diğer yazılarına dokunulmaz.

## Bilmen gerekenler

- **Claude Code'un modeli değişmez.** Kendi Claude hesabınla çalışmaya devam eder. Ücretsiz modeller OmniRoute ve FreeLLMAPI adreslerini kullanan uygulamalar içindir.
- **Anahtarsız modeller küçüktür.** Daha iyi modeller ve gerçek bir yedek zinciri için kendi ücretsiz sağlayıcı anahtarlarını [OmniRoute paneline](http://localhost:20128) ekle. Her sağlayıcının kendi kullanım şartları geçerlidir.
- **Gizlilik:** Ücretsiz sağlayıcılara gönderilen metinler üçüncü taraflara gider. Özel kod veya kişisel bilgi gönderme.
- FreeLLMAPI'nin Windows kurulum dosyası imzasızdır. Kurulum, dosyayı çalıştırmadan önce SHA-256 özetini GitHub'daki değerle karşılaştırır.

## Kaldırma

```powershell
irm https://raw.githubusercontent.com/53Studios/53Studios-Gaming-Mod/main/uninstall.ps1 | iex
```

## English

Paste this into PowerShell:

```powershell
irm https://raw.githubusercontent.com/53Studios/53Studios-Gaming-Mod/main/install.ps1 | iex
```

It installs the five tools above from their official sources, starts OmniRoute and FreeLLMAPI with Windows, limits OmniRoute to your own computer, and adds a short block to `~/.claude/CLAUDE.md` so that Claude Code uses the tools on its own. You need Windows 10/11 and Claude Code. Claude Code keeps using your own Claude account. For stronger free models, add your own provider keys in the [OmniRoute dashboard](http://localhost:20128). Prompts sent to free providers go to third parties.

## Lisans / License

Bu depodaki kurulum betikleri [MIT](LICENSE) lisanslıdır. Araçlar bu depoda bulunmaz, kendi kaynaklarından indirilir ve kendi lisanslarına tabidir. 53Studios bu araçların geliştiricisi değildir ve onlarla resmi bir bağı yoktur.

*The scripts here are MIT licensed. The tools are not included in this repository; they are downloaded from their own sources under their own licenses. 53Studios did not create them and is not affiliated with their authors.*
