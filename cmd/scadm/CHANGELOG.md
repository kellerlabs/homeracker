# Changelog

## [0.14.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.13.1...scadm-v0.14.0) (2026-12-31)


### ✨ Features

* **scadm:** install fonts from scadm.json ([#680](https://github.com/kellerlabs/homeracker/issues/680)) ([6c2246c](https://github.com/kellerlabs/homeracker/commit/6c2246c1efdcd52579c1f402b11bbd65a4be58f9))

## [0.13.1](https://github.com/kellerlabs/homeracker/compare/scadm-v0.13.0...scadm-v0.13.1) (2026-12-25)


### 🐛 Bug Fixes

* **scadm:** keep the module after a braceless one when flattening ([#666](https://github.com/kellerlabs/homeracker/issues/666)) ([4bbc4fa](https://github.com/kellerlabs/homeracker/commit/4bbc4fa53cd4fb8da15cc046aab2f3d635972603))

## [0.13.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.12.0...scadm-v0.13.0) (2026-12-13)


### ✨ Features

* **scadm:** inline JSON imports when flattening ([#658](https://github.com/kellerlabs/homeracker/issues/658)) ([8a5ba22](https://github.com/kellerlabs/homeracker/commit/8a5ba2293be06431edbc99ce15203e9654fbc17b))

## [0.12.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.11.0...scadm-v0.12.0) (2026-10-05)


### ✨ Features

* **scadfmt:** write VS Code settings into a .code-workspace file; fail PRs on surviving mutants ([#531](https://github.com/kellerlabs/homeracker/issues/531)) ([942938e](https://github.com/kellerlabs/homeracker/commit/942938e911508123dd11ee481c4f3281266c2cd3))

## [0.11.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.10.1...scadm-v0.11.0) (2026-09-27)


### ✨ Features

* **scadm:** gate unit coverage at 90% and run weekly mutation tests ([#507](https://github.com/kellerlabs/homeracker/issues/507)) ([0600151](https://github.com/kellerlabs/homeracker/commit/060015180e8fdbf82a5844b68e21862c0e939546))
* **scadm:** scope mutation tests to changed functions, report weekly to Discord ([#509](https://github.com/kellerlabs/homeracker/issues/509)) ([a252759](https://github.com/kellerlabs/homeracker/commit/a252759ec6aac611df17898c0211c2b4a0c0f00e))

## [0.10.1](https://github.com/kellerlabs/homeracker/compare/scadm-v0.10.0...scadm-v0.10.1) (2026-09-14)


### ♻️ Code Refactoring

* **instructions:** make AGENTS.md canonical and align docs with house-style ([#484](https://github.com/kellerlabs/homeracker/issues/484)) ([ef337d5](https://github.com/kellerlabs/homeracker/commit/ef337d57ba903edb2602e5dc6b36c18c2fe36a8d))

## [0.10.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.9.0...scadm-v0.10.0) (2026-07-04)


### ✨ Features

* **scadm:** parallelize model rendering ([#428](https://github.com/kellerlabs/homeracker/issues/428)) ([dac9d50](https://github.com/kellerlabs/homeracker/commit/dac9d50fab3d5934904d8cae0714a890edd7d759))

## [0.9.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.8.0...scadm-v0.9.0) (2026-06-20)


### ✨ Features

* **skills:** add grill-my-plan skill + exclude tests from pylint ([#410](https://github.com/kellerlabs/homeracker/issues/410)) ([13cdb17](https://github.com/kellerlabs/homeracker/commit/13cdb17c8f9c7b64d08cb359409ad6fe828aac68))


### 🐛 Bug Fixes

* **scadm:** ignore semicolons inside strings when flattening definitions ([#408](https://github.com/kellerlabs/homeracker/issues/408)) ([848f044](https://github.com/kellerlabs/homeracker/commit/848f0448b29bf444f25063e5cce67d001699e7b9))

## [0.8.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.7.0...scadm-v0.8.0) (2026-05-10)


### ✨ Features

* **scadm:** add export-png command and decision-records skill ([#366](https://github.com/kellerlabs/homeracker/issues/366)) ([4fac176](https://github.com/kellerlabs/homeracker/commit/4fac17681d01b9cb58f98809fbb37494db55445e))

## [0.7.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.6.3...scadm-v0.7.0) (2026-04-18)


### ✨ Features

* **flatten:** resilient parsing, dead-code elimination, section tolerance ([#327](https://github.com/kellerlabs/homeracker/issues/327)) ([3509d66](https://github.com/kellerlabs/homeracker/commit/3509d660beaffba18146d43faa64d78390e17944))
* **scadm:** dynamic OpenSCAD version resolution ([#311](https://github.com/kellerlabs/homeracker/issues/311)) ([026c5d8](https://github.com/kellerlabs/homeracker/commit/026c5d85cfbaa599ff6ffc838017f1eb3c8b9942))


### 🐛 Bug Fixes

* **scadm:** remove searchPaths from vscode settings ([1b09f88](https://github.com/kellerlabs/homeracker/commit/1b09f887af6cf297d4055ecac29e112776cc7ec6))
* **scadm:** remove searchPaths from vscode settings ([#342](https://github.com/kellerlabs/homeracker/issues/342)) ([d960286](https://github.com/kellerlabs/homeracker/commit/d960286b5fcfa6d839bc5580b84c4a926599d706))


### 📦 Dependencies

* update openscad nightly to v2026.04.16 ([#339](https://github.com/kellerlabs/homeracker/issues/339)) ([8109557](https://github.com/kellerlabs/homeracker/commit/8109557c15c2d67418eddb5c3f118ec07476b2f2))

## [0.6.3](https://github.com/kellerlabs/homeracker/compare/scadm-v0.6.2...scadm-v0.6.3) (2026-04-11)


### 📦 Dependencies

* update openscad nightly to v2026.04.08 ([#322](https://github.com/kellerlabs/homeracker/issues/322)) ([ab8340f](https://github.com/kellerlabs/homeracker/commit/ab8340f163deb35015fcdcb4d37729e6f60bdbd8))

## [0.6.2](https://github.com/kellerlabs/homeracker/compare/scadm-v0.6.1...scadm-v0.6.2) (2026-04-06)


### 📦 Dependencies

* update openscad nightly to v2026.04.03 ([#313](https://github.com/kellerlabs/homeracker/issues/313)) ([d3e23fe](https://github.com/kellerlabs/homeracker/commit/d3e23fe663f83f83b1ac922adb1e60f28a608acc))
* update openscad nightly to v2026.04.04 ([#315](https://github.com/kellerlabs/homeracker/issues/315)) ([97d4093](https://github.com/kellerlabs/homeracker/commit/97d40934437f7269ce0f691232bb2230e1a3bd52))

## [0.6.1](https://github.com/kellerlabs/homeracker/compare/scadm-v0.6.0...scadm-v0.6.1) (2026-03-29)


### 📦 Dependencies

* update openscad nightly to v2026.03.28 ([#304](https://github.com/kellerlabs/homeracker/issues/304)) ([ce843da](https://github.com/kellerlabs/homeracker/commit/ce843da3951053badac8de6d6fe63c2154828874))


### 🔧 Miscellaneous

* untrack .flatten-checksums and cache it in CI ([#301](https://github.com/kellerlabs/homeracker/issues/301)) ([c2438c2](https://github.com/kellerlabs/homeracker/commit/c2438c290fd8a5fbfd94b61477226be0ef01e953))

## [0.6.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.5.3...scadm-v0.6.0) (2026-03-23)


### ✨ Features

* **scadm:** add --source and --flattened flags to render command ([#294](https://github.com/kellerlabs/homeracker/issues/294)) ([98a53ed](https://github.com/kellerlabs/homeracker/commit/98a53ed447be7a698d976dd44b41c9ae998fc436))


### 📦 Dependencies

* update openscad nightly to v2026.03.20 ([#291](https://github.com/kellerlabs/homeracker/issues/291)) ([a42cc01](https://github.com/kellerlabs/homeracker/commit/a42cc01b3b7ccf7b2d8fcb01ae5af95161a6b618))
* update openscad nightly to v2026.03.22 ([#297](https://github.com/kellerlabs/homeracker/issues/297)) ([5901af2](https://github.com/kellerlabs/homeracker/commit/5901af28d0968a7a2b2526f540fb674f6e74ff45))

## [0.5.3](https://github.com/kellerlabs/homeracker/compare/scadm-v0.5.2...scadm-v0.5.3) (2026-03-20)


### 🐛 Bug Fixes

* **scadm:** hash flatten.py at fixed position in compute_checksum ([#289](https://github.com/kellerlabs/homeracker/issues/289)) ([a584dc2](https://github.com/kellerlabs/homeracker/commit/a584dc29201019840ca389d2f0420de8b704d136))

## [0.5.2](https://github.com/kellerlabs/homeracker/compare/scadm-v0.5.1...scadm-v0.5.2) (2026-03-20)


### 🐛 Bug Fixes

* **scadm:** sort deps by relative path in compute_checksum ([#287](https://github.com/kellerlabs/homeracker/issues/287)) ([b0a6be7](https://github.com/kellerlabs/homeracker/commit/b0a6be7c682728cda729950855bec71ebd473296))

## [0.5.1](https://github.com/kellerlabs/homeracker/compare/scadm-v0.5.0...scadm-v0.5.1) (2026-03-20)


### 📚 Documentation

* **scadm:** add flatten file structure conventions ([7d644bc](https://github.com/kellerlabs/homeracker/commit/7d644bc56b84edceb3f758f0746544183ebdbefc))


### 🔧 Miscellaneous

* **sync-instructions:** address PR review feedback ([00f4b4c](https://github.com/kellerlabs/homeracker/commit/00f4b4c1c450cdccdcfe07f07e46165a1efdc0a6))


### ♻️ Code Refactoring

* rename makerworld/ directories to flattened/ ([#284](https://github.com/kellerlabs/homeracker/issues/284)) ([8c937db](https://github.com/kellerlabs/homeracker/commit/8c937db5ace61cc3a0bade19aa258587db86cdff))

## [0.5.0](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.11...scadm-v0.5.0) (2026-03-20)


### ✨ Features

* **scadm:** add flatten and render subcommands ([#283](https://github.com/kellerlabs/homeracker/issues/283)) ([9816c3c](https://github.com/kellerlabs/homeracker/commit/9816c3ccebf0c0a012376dc4158a6c2dcfd70bd3))

## [0.4.11](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.10...scadm-v0.4.11) (2026-03-15)


### 📦 Dependencies

* update openscad nightly to v2026.03.14 ([#263](https://github.com/kellerlabs/homeracker/issues/263)) ([7a0aead](https://github.com/kellerlabs/homeracker/commit/7a0aead7d97c07fee22003efd0268cf83d016726))

## [0.4.10](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.9...scadm-v0.4.10) (2026-03-01)


### 📦 Dependencies

* update openscad nightly to v2026.02.25 ([#247](https://github.com/kellerlabs/homeracker/issues/247)) ([46b50a7](https://github.com/kellerlabs/homeracker/commit/46b50a7c8c979c708965bc8ed6641b279ced12b9))
* update openscad nightly to v2026.03.01 ([#252](https://github.com/kellerlabs/homeracker/issues/252)) ([d6f44de](https://github.com/kellerlabs/homeracker/commit/d6f44dee43bec06a9cea88ba1de920c0330f9898))

## [0.4.9](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.8...scadm-v0.4.9) (2026-02-22)


### 📦 Dependencies

* update openscad nightly to v2026.02.19 ([#240](https://github.com/kellerlabs/homeracker/issues/240)) ([b76725c](https://github.com/kellerlabs/homeracker/commit/b76725cc52963825bb224d3bd37564247fdee0a9))

## [0.4.8](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.7...scadm-v0.4.8) (2026-02-15)


### 📦 Dependencies

* update openscad nightly to v2026.02.09 ([#227](https://github.com/kellerlabs/homeracker/issues/227)) ([6d292d3](https://github.com/kellerlabs/homeracker/commit/6d292d358b9dd8aa61e210a0c7782afb73ac8d85))
* update openscad nightly to v2026.02.13 ([#230](https://github.com/kellerlabs/homeracker/issues/230)) ([6a23b48](https://github.com/kellerlabs/homeracker/commit/6a23b48f7047add55401295135ebac7e88324810))
* update openscad nightly to v2026.02.15 ([#236](https://github.com/kellerlabs/homeracker/issues/236)) ([fd4f1db](https://github.com/kellerlabs/homeracker/commit/fd4f1db6a5961ce4939474e894588cf806bb5bad))

## [0.4.7](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.6...scadm-v0.4.7) (2026-02-09)


### 📦 Dependencies

* update dependency openscad-windows to v2026.02.07 ([#222](https://github.com/kellerlabs/homeracker/issues/222)) ([94928af](https://github.com/kellerlabs/homeracker/commit/94928af85cb9445bd6702427f8f48b75518020f6))


### 📚 Documentation

* **scadm:** fix homeracker version ref ([6c68b2e](https://github.com/kellerlabs/homeracker/commit/6c68b2e145030411f728ec6c29f39ae21efa40e1))

## [0.4.6](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.5...scadm-v0.4.6) (2026-02-02)


### 📦 Dependencies

* update dependency openscad-windows to v2026.01.29 ([#214](https://github.com/kellerlabs/homeracker/issues/214)) ([7e49ff6](https://github.com/kellerlabs/homeracker/commit/7e49ff6f389a475173113a0e31480dea2af42810))
* update dependency openscad-windows to v2026.02.01 ([#218](https://github.com/kellerlabs/homeracker/issues/218)) ([8a04981](https://github.com/kellerlabs/homeracker/commit/8a0498182cdd044d4c0e74e36677f1ba928faceb))

## [0.4.5](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.4...scadm-v0.4.5) (2026-01-25)


### 📦 Dependencies

* update dependency openscad-windows to v2026.01.19 ([#210](https://github.com/kellerlabs/homeracker/issues/210)) ([c57df5a](https://github.com/kellerlabs/homeracker/commit/c57df5adcf7967cf6e21b5fa8d622673bd7fc38e))
* update dependency openscad-windows to v2026.01.25 ([#211](https://github.com/kellerlabs/homeracker/issues/211)) ([e4f6407](https://github.com/kellerlabs/homeracker/commit/e4f640767a17eba1c7e8dd5efc208515cc1b47cf))

## [0.4.4](https://github.com/kellerlabs/homeracker/compare/scadm-v0.4.3...scadm-v0.4.4) (2026-01-18)


### 📦 Dependencies

* update dependency openscad-windows to v2026.01.18 ([#202](https://github.com/kellerlabs/homeracker/issues/202)) ([b7098c9](https://github.com/kellerlabs/homeracker/commit/b7098c985831d87701509cb4d5e29b9e9f194405))


### ♻️ Code Refactoring

* update repository references from kellervater to kellerlabs ([#198](https://github.com/kellerlabs/homeracker/issues/198)) ([8e5717b](https://github.com/kellerlabs/homeracker/commit/8e5717bf0ee1b8b2e06d247fccb83eced79f06ee))

## [0.4.3](https://github.com/kellervater/homeracker/compare/scadm-v0.4.2...scadm-v0.4.3) (2026-01-04)


### 📦 Dependencies

* update dependency openscad-windows to v2026.01.03 ([#186](https://github.com/kellervater/homeracker/issues/186)) ([fce4a5a](https://github.com/kellervater/homeracker/commit/fce4a5ae4af4324405e63a119a5204fa941819ac))
* update openscad nightly to v2026 ([#182](https://github.com/kellervater/homeracker/issues/182)) ([45efd5c](https://github.com/kellervater/homeracker/commit/45efd5c58e53859d94c5af7bfe08a8f8bc75003e))

## [0.4.2](https://github.com/kellervater/homeracker/compare/scadm-v0.4.1...scadm-v0.4.2) (2025-12-28)


### 📦 Dependencies

* update openscad nightly ([#165](https://github.com/kellervater/homeracker/issues/165)) ([7f8746c](https://github.com/kellervater/homeracker/commit/7f8746c1c923934d4e4eec0a87b140849aa55919))
* update openscad nightly ([#168](https://github.com/kellervater/homeracker/issues/168)) ([fe441bd](https://github.com/kellervater/homeracker/commit/fe441bd91f4019676d52981e70cb88ca8a09ca56))
* update openscad nightly ([#171](https://github.com/kellervater/homeracker/issues/171)) ([fccf876](https://github.com/kellervater/homeracker/commit/fccf87602d08aef6c9aa0ea41d6ad1353ca9eb93))

## [0.4.1](https://github.com/kellervater/homeracker/compare/scadm-v0.4.0...scadm-v0.4.1) (2025-12-20)


### 📦 Dependencies

* update openscad nightly ([#161](https://github.com/kellervater/homeracker/issues/161)) ([c22aa62](https://github.com/kellervater/homeracker/commit/c22aa62536b6664a6aa112ac5424bc39b5593163))

## [0.4.0](https://github.com/kellervater/homeracker/compare/scadm-v0.3.0...scadm-v0.4.0) (2025-12-15)


### ✨ Features

* **scadm:** add --version flag ([#140](https://github.com/kellervater/homeracker/issues/140)) ([5a7d98c](https://github.com/kellervater/homeracker/commit/5a7d98cfd33c36f9d6e1df95181c42c5c6195b2f))


### 📦 Dependencies

* update openscad nightly ([#148](https://github.com/kellervater/homeracker/issues/148)) ([29756dd](https://github.com/kellervater/homeracker/commit/29756ddfd902c61add8094f56d17e8b709789eda))

## [0.3.0](https://github.com/kellervater/homeracker/compare/scadm-v0.2.1...scadm-v0.3.0) (2025-12-08)


### ✨ Features

* **scadm:** add Python extension support to vscode command ([#133](https://github.com/kellervater/homeracker/issues/133)) ([0bee683](https://github.com/kellervater/homeracker/commit/0bee683232593428290fe116fd7af9ce2c732816))
* **scadm:** add vscode command for extension management ([#131](https://github.com/kellervater/homeracker/issues/131)) ([573c9dd](https://github.com/kellervater/homeracker/commit/573c9ddbbe420c0bd4f1631e240a54e9bac5d5d3))

## [0.2.1](https://github.com/kellervater/homeracker/compare/scadm-v0.2.0...scadm-v0.2.1) (2025-12-07)


### 📦 Dependencies

* update openscad nightly ([#124](https://github.com/kellervater/homeracker/issues/124)) ([b12fc92](https://github.com/kellervater/homeracker/commit/b12fc92673c85ecd519e5875aed2c68d55a3a2ad))

## [0.2.0](https://github.com/kellervater/homeracker/compare/scadm-v0.1.0...scadm-v0.2.0) (2025-12-07)


### ✨ Features

* implement custom dependency manager and renovate preset ([#106](https://github.com/kellervater/homeracker/issues/106)) ([96393d1](https://github.com/kellervater/homeracker/commit/96393d1e91c657abbbfc03465e0c089080300346))
