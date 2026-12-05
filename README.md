# Teruyan Challenge (Roblox)

An obstacle-course ("obby") game for Roblox, built around my original characters — Teruyan, Ameyan, Hareyan, and Sumayan. Developed solo by a Japanese indie creator, with an AI-assisted, multi-agent build/review workflow.

**Status:** in active development (friends-only testing; public release planned)

## About the game

- 9 stages of obstacle courses with a lobby hub, checkpoints, and gimmicks (moving platforms, double jump, wall runs, sky races, boss-style events)
- Original character IP created by the developer — the same characters also appear in a web mini-game and a smartwatch game (see below)
- Built almost entirely in code: stages, systems, and UI are generated and managed by Luau scripts rather than hand-placed parts

## Codebase at a glance

- **112 Luau files, ~55,000 lines** (server, client, shared)
- Main server script: ~13,800 lines covering stage construction and game systems
- 400+ internal builds published to the development place so far, each verified in-game before release
- Tooling: Rojo-style project layout, Luau type/compile checks, automated place-file verification

## Code samples

The [`samples/`](samples/) folder contains a few **unmodified client-side scripts** from the production codebase, published as a portfolio excerpt:

| File | What it does |
| --- | --- |
| `DoubleJump.client.lua` | Air-jump with a landing reset, plus a mushroom-glide variant |
| `CameraFix.client.lua` | Camera behavior fixes for course play |
| `TeruyanPetCoinPulse.client.lua` | Pet/coin visual feedback effects |
| `TeruyanSkyRaceRingFlash.client.lua` | Ring-pass flash effects for the sky race |

Server systems, data persistence, and network code are intentionally **not** published while the game is unreleased.

## Related projects

- **Web edition** — a browser mini-game with the same characters: [play it here](https://masaki2310.github.io/teruyan-challenge/) · [source](https://github.com/Masaki2310/teruyan-challenge)
- **Smartwatch edition** — Amazfit GTS 4 (Zepp OS) version, submitted for store review
- Updates and 4-panel comics on X: [@teruyan_otoku](https://x.com/teruyan_otoku)

## License / rights

© MASAKI. All rights reserved. The code samples are published for portfolio and review purposes only; no license is granted to reuse, redistribute, or create derivative works. Characters and artwork are the developer's original IP.

---

# てるやんチャレンジ（Roblox版）

オリジナルキャラクター「てるやん・あめやん・はれやん・すまやん」が活躍する、Robloxのアスレチック（obby）ゲーム。日本の個人開発者が、AIを活用した制作・検証ワークフローで開発中。

- 9ステージのアスレチックコース＋ロビー、チェックポイント、多彩なギミック
- ステージもシステムもUIも、ほぼ全てLuauスクリプトで生成・管理
- コードベース: Luau 112ファイル・約55,000行、内部ビルド400回超（公開前に実機検証）
- `samples/` には本番コードから抜粋したクライアント側スクリプトを未改変で掲載（サーバー・データ保存・通信まわりは未公開のため含めていません）

関連: [Web版（プレイ可能）](https://masaki2310.github.io/teruyan-challenge/) / Amazfit GTS 4 時計版（審査提出済み） / X [@teruyan_otoku](https://x.com/teruyan_otoku)

© MASAKI. All rights reserved.（掲載コードはポートフォリオ目的のみ。再利用・再配布のライセンスは付与しません）
