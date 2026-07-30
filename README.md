# orelia-resourcepack

Orelia RPGスイート（[orelia-core](https://github.com/orelia-mc/orelia-core) / [orelia-world](https://github.com/orelia-mc/orelia-world) / [orelia-extra](https://github.com/orelia-mc/orelia-extra) / [orelia-debug](https://github.com/orelia-mc/orelia-debug) / [orelia-serverutil](https://github.com/orelia-mc/orelia-serverutil)）向けのクライアント配布用リソースパックです。プラグイン本体はサーバー側のロジックのみを扱うため、武器・GUI・モブ/ボスの見た目をカスタマイズするアセット一式はこのリポジトリに分離しています。

対象バージョン: **Minecraft Java Edition 1.21.11**（`pack_format: 75`）

## ディレクトリ構成

```
orelia-resourcepack/
├── pack.mcmeta              # pack_format と説明文
├── pack.png                 # パックアイコン（現状プレースホルダー、要差し替え）
├── build.bat                # assets一式をdist/OreliaResourcePack.zipに固める
├── assets/
│   ├── minecraft/
│   │   └── items/           # バニラアイテムIDごとのモデル定義上書き（1.21.4以降の新形式）
│   │       └── golden_hoe.json
│   └── orelia/               # このパック独自の名前空間。アイテム/GUI/モブ用アセットはすべてここに置く
│       ├── models/item/      # カスタムアイテムモデル（items/*.jsonから参照される）
│       ├── textures/
│       │   ├── item/         # カスタムアイテムテクスチャ
│       │   ├── entity/       # モブ/ボスの見た目を差し替える場合のテクスチャ
│       │   ├── gui/          # 通常のGUI用テクスチャ（アイコン等）
│       │   └── font/gui/     # ビットマップフォント方式のGUIパネル画像
│       ├── font/
│       │   └── gui.json      # 上記パネル画像を私用領域の文字にマッピングするプロバイダ定義
│       └── sounds/           # カスタムサウンド（*.ogg）。使う場合はassets/orelia/sounds.jsonを追加する
```

## 1. アイテム/武器のカスタムテクスチャ（CustomModelData）

Minecraft 1.21.4以降、アイテムの見た目上書きは旧来の`overrides`ではなく、`assets/<namespace>/items/<バニラアイテムID>.json`に置く新形式に変わっています。この形式では`minecraft:custom_model_data`コンポーネントの**文字列**を`select`で判定するのが推奨です（数値インデックスの旧CustomModelDataは非推奨）。

`assets/minecraft/items/golden_hoe.json`がサンプルです。orelia-coreの魔法使いジョブの杖（`items.yml`の`magic_wand`、クワ素材を流用）を想定し、`custom_model_data`の文字列が`"orelia:magic_wand"`のときだけ`orelia:item/magic_wand`モデルに差し替え、それ以外は通常のバニラの鍬のままになります。

```json
{
  "model": {
    "type": "minecraft:select",
    "property": "minecraft:custom_model_data",
    "index": 0,
    "cases": [
      { "when": "orelia:magic_wand", "model": { "type": "minecraft:model", "model": "orelia:item/magic_wand" } }
    ],
    "fallback": { "type": "minecraft:model", "model": "minecraft:item/golden_hoe" }
  }
}
```

**運用ルール**: プラグイン側で`ItemStack`に`custom_model_data`の文字列を設定するときは、`"orelia:<items.ymlのID>"`という命名で統一する。新しい武器/防具を追加するたびに、対応するバニラベースアイテムの`assets/minecraft/items/*.json`に`case`を1つ追記し、実モデルとテクスチャを`assets/orelia/`配下に置く。

## 2. GUI/UIのカスタムテクスチャ

インベントリのタイトル文字列は`assets/orelia/font/gui.json`のようなビットマッププロバイダで、私用領域(PUA)の1文字に任意サイズの画像を割り当てられます。プラグイン側はGUIを開く際、タイトル文字列の中にその制御文字＋色コード（座標調整用の負のスペースなど）を仕込むことで、インベントリの9x6グリッドの上に独自デザインの背景画像を重ねて表示する、という一般的な手法です。

`assets/orelia/textures/font/gui/example_panel.png`（176x166のプレースホルダー）と`assets/orelia/font/gui.json`がその最小例です。実際に使う際は`ascent`/`height`をパネルサイズと表示したいインベントリの種類（チェスト/かまど等）に合わせて調整してください。座標合わせは基本的に試行錯誤になります。

## 3. モブ/ボスのカスタム見た目

このリポジトリ単体（純粋なリソースパックの範囲）でできるのは、バニラモブのテクスチャをそのまま差し替える方法です（例: `assets/minecraft/textures/entity/zombie/zombie.png`を上書き）。ただしこれは同じモブ種別すべてに影響するため、特定のボス1体だけ見た目を変えたい場合には不向きです。

個体ごとに異なる見た目を出したい場合（orelia-coreの`monster`/`boss`モジュールが想定するケース）は、プラグイン側でPaperのItem Display / Block Displayエンティティを使い、`custom_model_data`を設定したカスタムアイテムモデルをモブに追従させる方式を推奨します。この場合もモデル/テクスチャ自体は上記の「1. アイテム」と同じ`assets/orelia/models/item/`・`assets/orelia/textures/item/`に置きます。`assets/orelia/textures/entity/`フォルダは、単純な全体テクスチャ差し替えを行うモブ用に空けてあります。

## 4. サウンド・その他一般リソース

`assets/orelia/sounds/`に`*.ogg`を置き、`assets/orelia/sounds.json`でイベント名と紐付けます（現状このファイルは未作成 — 実際に音を追加するタイミングで作成してください）。

## ビルド

```
build.bat
```

`assets/`・`pack.mcmeta`・`pack.png`を`dist/OreliaResourcePack.zip`にまとめます（`dist/`はgitignore対象）。配布は各サーバーのリソースパックホスティング（またはPaperの`server.properties`の`resource-pack`設定）に合わせてこのzipをアップロードしてください。

## 既知の未整備事項

- `pack.png`と`magic_wand.png`・GUIパネル画像は全てプレースホルダーの単色画像です。実際のアートワークに差し替えが必要です。
- `assets/orelia/textures/gui/`・`assets/orelia/textures/entity/`は空フォルダのままです。
