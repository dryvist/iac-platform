# Changelog

## [1.122.0](https://github.com/dryvist/iac-platform/compare/v1.121.9...v1.122.0) (2027-01-02)


### Features

* **semaphore:** run twelve forks on the runner ([#1166](https://github.com/dryvist/iac-platform/issues/1166)) ([d543e91](https://github.com/dryvist/iac-platform/commit/d543e9176e6aad86fb1aff0324519e013eb17f14))

## [1.121.9](https://github.com/dryvist/iac-platform/compare/v1.121.8...v1.121.9) (2027-01-02)


### Bug Fixes

* **semaphore:** take only the exact ref from ls-remote ([#1164](https://github.com/dryvist/iac-platform/issues/1164)) ([60fba85](https://github.com/dryvist/iac-platform/commit/60fba8559780889cc3b95cc0e28d8ac9aba73190))

## [1.121.8](https://github.com/dryvist/iac-platform/compare/v1.121.7...v1.121.8) (2027-01-02)


### Performance

* **semaphore:** store collections of a moving ref by their commit ([#1162](https://github.com/dryvist/iac-platform/issues/1162)) ([7e178c2](https://github.com/dryvist/iac-platform/commit/7e178c202345a04ca591b159cb78f5ba5951b764))

## [1.121.7](https://github.com/dryvist/iac-platform/compare/v1.121.6...v1.121.7) (2027-01-02)


### Bug Fixes

* **semaphore:** give the server room for a large task report ([#1160](https://github.com/dryvist/iac-platform/issues/1160)) ([acf8ab7](https://github.com/dryvist/iac-platform/commit/acf8ab7b9584f55ee678f8bd68805cc3b4467c04))

## [1.121.6](https://github.com/dryvist/iac-platform/compare/v1.121.5...v1.121.6) (2027-01-02)


### Bug Fixes

* **deploy:** run without a site env file ([#1158](https://github.com/dryvist/iac-platform/issues/1158)) ([d0ab555](https://github.com/dryvist/iac-platform/commit/d0ab555c6fd33c518d4a8a73083c267b81946347))

## [1.121.5](https://github.com/dryvist/iac-platform/compare/v1.121.4...v1.121.5) (2027-01-01)


### Performance

* **semaphore:** install collections pinned to a commit once ([#1154](https://github.com/dryvist/iac-platform/issues/1154)) ([df81d32](https://github.com/dryvist/iac-platform/commit/df81d32ead7d3378678aa09a98df78ad92083cbd))

## [1.121.4](https://github.com/dryvist/iac-platform/compare/v1.121.3...v1.121.4) (2027-01-01)


### Bug Fixes

* **semaphore:** let nix collect unused store paths by itself ([#1153](https://github.com/dryvist/iac-platform/issues/1153)) ([157399a](https://github.com/dryvist/iac-platform/commit/157399a7a4335f5248afab32274538a205782af4))

## [1.121.3](https://github.com/dryvist/iac-platform/compare/v1.121.2...v1.121.3) (2026-12-29)


### Bug Fixes

* **terrakube:** add OpenTofu 1.13 to the release list ([#1150](https://github.com/dryvist/iac-platform/issues/1150)) ([f7f9653](https://github.com/dryvist/iac-platform/commit/f7f96534eb5d9897107764b250796ec2a021987f))

## [1.121.2](https://github.com/dryvist/iac-platform/compare/v1.121.1...v1.121.2) (2026-12-29)


### Bug Fixes

* **compose:** give each executor room for several provider sessions ([#1148](https://github.com/dryvist/iac-platform/issues/1148)) ([a820c03](https://github.com/dryvist/iac-platform/commit/a820c03c99e1c0ff8268ecdaa46a8e27a99ff859))

## [1.121.1](https://github.com/dryvist/iac-platform/compare/v1.121.0...v1.121.1) (2026-12-24)


### Bug Fixes

* **semaphore:** end a run stopped at its time limit with exit code 124 ([#1143](https://github.com/dryvist/iac-platform/issues/1143)) ([9f1bb5c](https://github.com/dryvist/iac-platform/commit/9f1bb5c1a2adaf816755d467746a2422c55c515b))

## [1.121.0](https://github.com/dryvist/iac-platform/compare/v1.120.0...v1.121.0) (2026-12-24)


### Features

* **ci:** call the shared agent workflows at v4 ([#1141](https://github.com/dryvist/iac-platform/issues/1141)) ([34820d3](https://github.com/dryvist/iac-platform/commit/34820d3899a9d0c73d089cf10d962cff8cffae5c))

## [1.120.0](https://github.com/dryvist/iac-platform/compare/v1.119.0...v1.120.0) (2026-12-24)


### Features

* **semaphore:** stop every group template at 15 minutes at most ([#1136](https://github.com/dryvist/iac-platform/issues/1136)) ([b65668a](https://github.com/dryvist/iac-platform/commit/b65668a7be301aec486aa0ab55febef0903cc3a9))

## [1.119.0](https://github.com/dryvist/iac-platform/compare/v1.118.0...v1.119.0) (2026-12-24)


### Features

* **semaphore:** give group templates one tight task rail ([#1134](https://github.com/dryvist/iac-platform/issues/1134)) ([3891812](https://github.com/dryvist/iac-platform/commit/389181295b678d551bd451995563986973d247f2))

## [1.118.0](https://github.com/dryvist/iac-platform/compare/v1.117.0...v1.118.0) (2026-12-24)


### Features

* **semaphore:** add the Hermes proxy template ([#1132](https://github.com/dryvist/iac-platform/issues/1132)) ([418342f](https://github.com/dryvist/iac-platform/commit/418342fff1c4aab991213a3a0f77e5c384313b36))

## [1.117.0](https://github.com/dryvist/iac-platform/compare/v1.116.0...v1.117.0) (2026-12-23)


### Features

* **deploy:** pass the repository map source to the wall role ([#1092](https://github.com/dryvist/iac-platform/issues/1092)) ([803b964](https://github.com/dryvist/iac-platform/commit/803b9648823ad14469e9d21608d5613745446df4))

## [1.116.0](https://github.com/dryvist/iac-platform/compare/v1.115.0...v1.116.0) (2026-12-23)


### Features

* **semaphore:** add the DNS template of ansible-networking ([#1126](https://github.com/dryvist/iac-platform/issues/1126)) ([c76ef09](https://github.com/dryvist/iac-platform/commit/c76ef090a43baff192fe1d47589dd5a264df0937))

## [1.115.0](https://github.com/dryvist/iac-platform/compare/v1.114.0...v1.115.0) (2026-12-23)


### Features

* **semaphore:** run several tasks of the apps and ai projects at once ([#1123](https://github.com/dryvist/iac-platform/issues/1123)) ([fddde95](https://github.com/dryvist/iac-platform/commit/fddde95766777b34f6fa8fe266ec8df06a946bbb))

## [1.114.0](https://github.com/dryvist/iac-platform/compare/v1.113.1...v1.114.0) (2026-12-23)


### Features

* **semaphore:** add the templates of the remaining group repositories ([#1121](https://github.com/dryvist/iac-platform/issues/1121)) ([e50835f](https://github.com/dryvist/iac-platform/commit/e50835f5c6b1252c69fb6419b11f3172e8e10873))

## [1.113.1](https://github.com/dryvist/iac-platform/compare/v1.113.0...v1.113.1) (2026-12-23)


### Bug Fixes

* **semaphore:** give the database deployment an hour ([#1118](https://github.com/dryvist/iac-platform/issues/1118)) ([483eeec](https://github.com/dryvist/iac-platform/commit/483eeec1cac0b13b36b932dd1310261a7daedf52))

## [1.113.0](https://github.com/dryvist/iac-platform/compare/v1.112.0...v1.113.0) (2026-12-23)


### Features

* **semaphore:** add the Authelia template of the security repository ([#1115](https://github.com/dryvist/iac-platform/issues/1115)) ([32bdf56](https://github.com/dryvist/iac-platform/commit/32bdf56eca1b6b2d0897bd4732d2d79926d91330))

## [1.112.0](https://github.com/dryvist/iac-platform/compare/v1.111.0...v1.112.0) (2026-12-23)


### Features

* **semaphore:** add the templates for observability and Traefik ([#1111](https://github.com/dryvist/iac-platform/issues/1111)) ([eb3177c](https://github.com/dryvist/iac-platform/commit/eb3177cebb4b3c4b8ba5f23bad576219c664582b))

## [1.111.0](https://github.com/dryvist/iac-platform/compare/v1.110.1...v1.111.0) (2026-12-23)


### Features

* **semaphore:** name the business repository as GitHub does ([#1108](https://github.com/dryvist/iac-platform/issues/1108)) ([c9fe7b8](https://github.com/dryvist/iac-platform/commit/c9fe7b80ced039149d9ddd628d096fc126faac5b))

## [1.110.1](https://github.com/dryvist/iac-platform/compare/v1.110.0...v1.110.1) (2026-12-23)


### Bug Fixes

* **semaphore:** pass the collections path to the runner's tasks ([#1105](https://github.com/dryvist/iac-platform/issues/1105)) ([51e35dd](https://github.com/dryvist/iac-platform/commit/51e35dd4e1415059c9f5b5ad443119474c03abd0))

## [1.110.0](https://github.com/dryvist/iac-platform/compare/v1.109.0...v1.110.0) (2026-12-23)


### Features

* **semaphore:** add the templates of five group repositories ([#1104](https://github.com/dryvist/iac-platform/issues/1104)) ([6c11005](https://github.com/dryvist/iac-platform/commit/6c1100547cb143853e22b35f4af1e4606d454fea))

## [1.109.0](https://github.com/dryvist/iac-platform/compare/v1.108.4...v1.109.0) (2026-12-23)


### Features

* **semaphore:** add the ansible-networking repository and its HAProxy template ([#1102](https://github.com/dryvist/iac-platform/issues/1102)) ([897764a](https://github.com/dryvist/iac-platform/commit/897764a66bc23e7bf3546318145d68a9f077a5b6))

## [1.108.4](https://github.com/dryvist/iac-platform/compare/v1.108.3...v1.108.4) (2026-12-23)


### Bug Fixes

* **semaphore:** fix the commit at the start of a run and install exact versions once ([#1100](https://github.com/dryvist/iac-platform/issues/1100)) ([00226be](https://github.com/dryvist/iac-platform/commit/00226be7309710c17bc8b16c03a23434fb055e58))
* **terrakube:** let notifications reach the internal alert hub ([#1099](https://github.com/dryvist/iac-platform/issues/1099)) ([507a3c9](https://github.com/dryvist/iac-platform/commit/507a3c9f0b10c66d864d726ecb4d007a6769f5b1))

## [1.108.3](https://github.com/dryvist/iac-platform/compare/v1.108.2...v1.108.3) (2026-12-23)


### Bug Fixes

* **semaphore:** lock the AWS provider for both platforms ([#1095](https://github.com/dryvist/iac-platform/issues/1095)) ([31910d9](https://github.com/dryvist/iac-platform/commit/31910d9c1c78528f19f53307386d179f6604ff9a))
* **terrakube:** end hung runs after one hour and unanswered approvals after four ([#1096](https://github.com/dryvist/iac-platform/issues/1096)) ([67ac78d](https://github.com/dryvist/iac-platform/commit/67ac78de30dad11a430d51992398e70e33dda36a))

## [1.108.2](https://github.com/dryvist/iac-platform/compare/v1.108.1...v1.108.2) (2026-12-23)


### Bug Fixes

* **semaphore:** keep Sunday morning free for the node upgrades ([#1093](https://github.com/dryvist/iac-platform/issues/1093)) ([cd333b5](https://github.com/dryvist/iac-platform/commit/cd333b5de900df7fc0823bbd9e4922e31561f2df))

## [1.108.1](https://github.com/dryvist/iac-platform/compare/v1.108.0...v1.108.1) (2026-12-23)


### Bug Fixes

* **semaphore:** run the router and runner converges on schedule again ([#1088](https://github.com/dryvist/iac-platform/issues/1088)) ([88f4d9f](https://github.com/dryvist/iac-platform/commit/88f4d9fcb80dfa56482a14d4767d96ea58c5ae76))

## [1.108.0](https://github.com/dryvist/iac-platform/compare/v1.107.0...v1.108.0) (2026-12-23)


### Features

* **semaphore:** run one Proxmox node upgrade per template ([#1089](https://github.com/dryvist/iac-platform/issues/1089)) ([15a439e](https://github.com/dryvist/iac-platform/commit/15a439e01cf692752061b4c3ac336c5270f45b43))

## [1.107.0](https://github.com/dryvist/iac-platform/compare/v1.106.3...v1.107.0) (2026-12-23)


### Features

* **ci:** separate Semaphore catalog and wrapper checks ([#1061](https://github.com/dryvist/iac-platform/issues/1061)) ([a5f1182](https://github.com/dryvist/iac-platform/commit/a5f1182fd664388ff94663f437d942d3ecf9d0af))


### Bug Fixes

* **semaphore:** start the weekly guest upgrade as one run ([#1086](https://github.com/dryvist/iac-platform/issues/1086)) ([cb88ee8](https://github.com/dryvist/iac-platform/commit/cb88ee8f3cd0aa9a43752caae5286bdd33544eee))

## [1.106.3](https://github.com/dryvist/iac-platform/compare/v1.106.2...v1.106.3) (2026-12-23)


### Bug Fixes

* **semaphore:** keep three schedules paused in code ([#1084](https://github.com/dryvist/iac-platform/issues/1084)) ([f14cfd8](https://github.com/dryvist/iac-platform/commit/f14cfd8b1f58f0da0df75d5c60b289c08aff7c83))

## [1.106.2](https://github.com/dryvist/iac-platform/compare/v1.106.1...v1.106.2) (2026-12-23)


### Bug Fixes

* **semaphore:** set the cron times of the scheduled converges ([#1082](https://github.com/dryvist/iac-platform/issues/1082)) ([6114c07](https://github.com/dryvist/iac-platform/commit/6114c07170a9b505408848f4f68546b2ff42318e))

## [1.106.1](https://github.com/dryvist/iac-platform/compare/v1.106.0...v1.106.1) (2026-12-22)


### Bug Fixes

* **semaphore:** limit the Hatchet converge to its host group ([#1080](https://github.com/dryvist/iac-platform/issues/1080)) ([5d7ad46](https://github.com/dryvist/iac-platform/commit/5d7ad46ccabeeef152b468811975004643c73260))

## [1.106.0](https://github.com/dryvist/iac-platform/compare/v1.105.0...v1.106.0) (2026-12-22)


### Features

* **semaphore:** converge the Hatchet hosts weekly ([#1078](https://github.com/dryvist/iac-platform/issues/1078)) ([67a8350](https://github.com/dryvist/iac-platform/commit/67a8350cc1e7ed86ecbda336feb49ee53b658b0e))

## [1.105.0](https://github.com/dryvist/iac-platform/compare/v1.104.1...v1.105.0) (2026-12-22)


### Features

* **semaphore:** run one converge per project at the same time ([#1076](https://github.com/dryvist/iac-platform/issues/1076)) ([9de0f75](https://github.com/dryvist/iac-platform/commit/9de0f759682edf6617ca9a76ac7c1dcba4f832d6))

## [1.104.1](https://github.com/dryvist/iac-platform/compare/v1.104.0...v1.104.1) (2026-12-22)


### Bug Fixes

* **semaphore:** run the pull-request dispatch beside the converges ([#1074](https://github.com/dryvist/iac-platform/issues/1074)) ([c9db4f4](https://github.com/dryvist/iac-platform/commit/c9db4f403120c655d043f1be611fcfc8d8f30f35))

## [1.104.0](https://github.com/dryvist/iac-platform/compare/v1.103.0...v1.104.0) (2026-12-22)


### Features

* **semaphore:** add the workstation recovery job ([#1071](https://github.com/dryvist/iac-platform/issues/1071)) ([6b20f97](https://github.com/dryvist/iac-platform/commit/6b20f97bc513e80d9a998803424583fcd24beda6))


### Bug Fixes

* **semaphore:** run one task per project so converges queue in order ([#1072](https://github.com/dryvist/iac-platform/issues/1072)) ([f61f6e7](https://github.com/dryvist/iac-platform/commit/f61f6e7df4badcfc329557a74d5034d8315cca81))

## [1.103.0](https://github.com/dryvist/iac-platform/compare/v1.102.2...v1.103.0) (2026-12-22)


### Features

* **agent:** qwen-code-local run j-ca75aeeffd63b2d7 ([86974be](https://github.com/dryvist/iac-platform/commit/86974bee8e6e84ac1b5f843cb7add29dc1c9f953))
* **semaphore:** add an on-demand rotation template for agent-workstation ([#1069](https://github.com/dryvist/iac-platform/issues/1069)) ([86974be](https://github.com/dryvist/iac-platform/commit/86974bee8e6e84ac1b5f843cb7add29dc1c9f953))

## [1.102.2](https://github.com/dryvist/iac-platform/compare/v1.102.1...v1.102.2) (2026-12-22)


### Bug Fixes

* **semaphore:** give the held-out evaluation a 1200-second rail ([#1067](https://github.com/dryvist/iac-platform/issues/1067)) ([bda5ae5](https://github.com/dryvist/iac-platform/commit/bda5ae5559294fd3040d6ba3d5bbc65878da90dd))

## [1.102.1](https://github.com/dryvist/iac-platform/compare/v1.102.0...v1.102.1) (2026-12-21)


### Bug Fixes

* **semaphore:** deploy smart home and apps from release tags ([#1065](https://github.com/dryvist/iac-platform/issues/1065)) ([89d0e1d](https://github.com/dryvist/iac-platform/commit/89d0e1dae2b9b5f794e0ee2c5bacc15445af14d5))

## [1.102.0](https://github.com/dryvist/iac-platform/compare/v1.101.0...v1.102.0) (2026-12-20)


### Features

* **semaphore:** give agent eval templates a 3300 s rail and add the weekly pass ([#1058](https://github.com/dryvist/iac-platform/issues/1058)) ([f9b4237](https://github.com/dryvist/iac-platform/commit/f9b4237e632b14c1362c53e122029759e31fada2))

## [1.101.0](https://github.com/dryvist/iac-platform/compare/v1.100.1...v1.101.0) (2026-12-20)


### Features

* **semaphore:** add the apps-log-policy converge template ([#1056](https://github.com/dryvist/iac-platform/issues/1056)) ([ce25a87](https://github.com/dryvist/iac-platform/commit/ce25a87af4bd4e6758cf89b9d451c15b23d97c37))

## [1.100.1](https://github.com/dryvist/iac-platform/compare/v1.100.0...v1.100.1) (2026-12-20)


### Bug Fixes

* **terrakube:** remove duplicate organization root ([#1052](https://github.com/dryvist/iac-platform/issues/1052)) ([da07785](https://github.com/dryvist/iac-platform/commit/da077853a817c047ffd3f3bb24d8410fe2fc65ce))

## [1.100.0](https://github.com/dryvist/iac-platform/compare/v1.99.3...v1.100.0) (2026-12-20)


### Features

* **semaphore:** schedule the nightly agent eval run ([#1053](https://github.com/dryvist/iac-platform/issues/1053)) ([7390be1](https://github.com/dryvist/iac-platform/commit/7390be1b3e6b075b645a3b50846fbee28c1715c0))

## [1.99.3](https://github.com/dryvist/iac-platform/compare/v1.99.2...v1.99.3) (2026-12-20)


### Bug Fixes

* **semaphore:** mint the git read credential for the requested repository's org ([#1050](https://github.com/dryvist/iac-platform/issues/1050)) ([ec8111f](https://github.com/dryvist/iac-platform/commit/ec8111f031552530d0a601ae10739f139e3ddf89))

## [1.99.2](https://github.com/dryvist/iac-platform/compare/v1.99.1...v1.99.2) (2026-12-20)


### Bug Fixes

* **smoke-test:** prove state storage against the stack's private store ([#1048](https://github.com/dryvist/iac-platform/issues/1048)) ([c035dbe](https://github.com/dryvist/iac-platform/commit/c035dbe73c8284f4a71c495f1f07f85d6a6eb9d5))

## [1.99.1](https://github.com/dryvist/iac-platform/compare/v1.99.0...v1.99.1) (2026-12-20)


### Bug Fixes

* **storage:** import the Terrakube lifecycle rule with a fixed ID ([#1046](https://github.com/dryvist/iac-platform/issues/1046)) ([c906270](https://github.com/dryvist/iac-platform/commit/c906270e2d9cea64ce2775a20e7e0d4220b3c685))

## [1.99.0](https://github.com/dryvist/iac-platform/compare/v1.98.2...v1.99.0) (2026-12-20)


### Features

* run three Terrakube executors ([#1044](https://github.com/dryvist/iac-platform/issues/1044)) ([8a5e6b7](https://github.com/dryvist/iac-platform/commit/8a5e6b7cbadf78032186aef9db25fc4d3d1683df))
* run three Terrakube executors with static workspace routing ([8a5e6b7](https://github.com/dryvist/iac-platform/commit/8a5e6b7cbadf78032186aef9db25fc4d3d1683df))

## [1.98.2](https://github.com/dryvist/iac-platform/compare/v1.98.1...v1.98.2) (2026-12-20)


### Bug Fixes

* **compose:** pass the storage init script as one argument ([#1042](https://github.com/dryvist/iac-platform/issues/1042)) ([0115262](https://github.com/dryvist/iac-platform/commit/011526278181bd437095d4d68021f8ff0a896c95))

## [1.98.1](https://github.com/dryvist/iac-platform/compare/v1.98.0...v1.98.1) (2026-12-20)


### Bug Fixes

* **compose:** pin Postgres to major 17 to match its data ([#1040](https://github.com/dryvist/iac-platform/issues/1040)) ([d77506f](https://github.com/dryvist/iac-platform/commit/d77506f0fa0908966f8f83d34e4a0d9810fdb96d))

## [1.98.0](https://github.com/dryvist/iac-platform/compare/v1.97.0...v1.98.0) (2026-12-20)


### Features

* **compose:** add private versioned Terrakube storage ([#1037](https://github.com/dryvist/iac-platform/issues/1037)) ([acf7d0f](https://github.com/dryvist/iac-platform/commit/acf7d0f4042406a31ec0dba6dc64d073096a88ae))

## [1.97.0](https://github.com/dryvist/iac-platform/compare/v1.96.1...v1.97.0) (2026-12-19)


### Features

* **semaphore:** run every status post from one template map ([#1035](https://github.com/dryvist/iac-platform/issues/1035)) ([e5c269f](https://github.com/dryvist/iac-platform/commit/e5c269f20c5e311691ac6826497ede3849295dcd))

## [1.96.1](https://github.com/dryvist/iac-platform/compare/v1.96.0...v1.96.1) (2026-12-19)


### Bug Fixes

* **dex:** keep signing keys across a restart with file-backed storage ([#1031](https://github.com/dryvist/iac-platform/issues/1031)) ([39e32ac](https://github.com/dryvist/iac-platform/commit/39e32ac9115d24536a22cf257e14a6cd4972a42f))

## [1.96.0](https://github.com/dryvist/iac-platform/compare/v1.95.2...v1.96.0) (2026-12-19)


### Features

* **semaphore:** read the apps catalog from the published inventory ([#1032](https://github.com/dryvist/iac-platform/issues/1032)) ([2ed9418](https://github.com/dryvist/iac-platform/commit/2ed94181dc905a2afb3ca0cfeaced97616b6cc73))

## [1.95.2](https://github.com/dryvist/iac-platform/compare/v1.95.1...v1.95.2) (2026-12-19)


### Bug Fixes

* **compose:** age-clean the runner checkouts and the provider cache ([#1026](https://github.com/dryvist/iac-platform/issues/1026)) ([ca8298f](https://github.com/dryvist/iac-platform/commit/ca8298f5217c92c38ae9278dddd490abe94f0313))

## [1.95.1](https://github.com/dryvist/iac-platform/compare/v1.95.0...v1.95.1) (2026-12-19)


### Bug Fixes

* **semaphore:** stop a stalled requirements install with the task rail ([#1023](https://github.com/dryvist/iac-platform/issues/1023)) ([edf86e3](https://github.com/dryvist/iac-platform/commit/edf86e3417c9ef5aecc6df4b492c51462145b470))

## [1.95.0](https://github.com/dryvist/iac-platform/compare/v1.94.2...v1.95.0) (2026-12-19)


### Features

* **agent:** opencode-qwen run j-21943e1ba2bc7677 ([df2ff68](https://github.com/dryvist/iac-platform/commit/df2ff684472cbad3e657221c993e9512b96b27ff))


### Bug Fixes

* **semaphore:** give ai-hermes-config a 3600-second rail ([#1022](https://github.com/dryvist/iac-platform/issues/1022)) ([df2ff68](https://github.com/dryvist/iac-platform/commit/df2ff684472cbad3e657221c993e9512b96b27ff))

## [1.94.2](https://github.com/dryvist/iac-platform/compare/v1.94.1...v1.94.2) (2026-12-19)


### Bug Fixes

* **semaphore:** give ai-hermes-config an 1800-second rail ([#1019](https://github.com/dryvist/iac-platform/issues/1019)) ([789b6ea](https://github.com/dryvist/iac-platform/commit/789b6ea0051abb84ea3b9cb5747ca6c8f94f9ea8))

## [1.94.1](https://github.com/dryvist/iac-platform/compare/v1.94.0...v1.94.1) (2026-12-19)


### Bug Fixes

* **semaphore:** capture nix store info stderr in the store guard ([#1016](https://github.com/dryvist/iac-platform/issues/1016)) ([e8c446f](https://github.com/dryvist/iac-platform/commit/e8c446fc142362aaa40149778ede447e198c3961))

## [1.94.0](https://github.com/dryvist/iac-platform/compare/v1.93.0...v1.94.0) (2026-12-19)


### Features

* **agent:** opencode-qwen run j-91d9267481d74d6e ([246d7bf](https://github.com/dryvist/iac-platform/commit/246d7bf207fb50795b096130ba06a4fb75a473bb))


### Bug Fixes

* **semaphore:** give the router converge template the full run rail ([#1015](https://github.com/dryvist/iac-platform/issues/1015)) ([246d7bf](https://github.com/dryvist/iac-platform/commit/246d7bf207fb50795b096130ba06a4fb75a473bb))

## [1.93.0](https://github.com/dryvist/iac-platform/compare/v1.92.2...v1.93.0) (2026-12-19)


### Features

* **semaphore:** post failed tasks of every project to the notifier ([#1013](https://github.com/dryvist/iac-platform/issues/1013)) ([a01cbc6](https://github.com/dryvist/iac-platform/commit/a01cbc6f8625b8ba5ed9cd30a88401dc1deaeba6))

## [1.92.2](https://github.com/dryvist/iac-platform/compare/v1.92.1...v1.92.2) (2026-12-19)


### Bug Fixes

* **semaphore:** guard the runner image nix store and git maintenance ([#1011](https://github.com/dryvist/iac-platform/issues/1011)) ([65ab591](https://github.com/dryvist/iac-platform/commit/65ab5910b00af1dc73b650090fe8ad4f75f51776))

## [1.92.1](https://github.com/dryvist/iac-platform/compare/v1.92.0...v1.92.1) (2026-12-19)


### Bug Fixes

* **semaphore:** create /nix/var/nix in the runner image ([#1008](https://github.com/dryvist/iac-platform/issues/1008)) ([f4a9025](https://github.com/dryvist/iac-platform/commit/f4a90254e04743d4fa5378f80c70c8f587f38ec6))

## [1.92.0](https://github.com/dryvist/iac-platform/compare/v1.91.1...v1.92.0) (2026-12-19)


### Features

* **semaphore:** accept extended apps catalog fields ([#1006](https://github.com/dryvist/iac-platform/issues/1006)) ([a6942eb](https://github.com/dryvist/iac-platform/commit/a6942ebb342b446b9dbfdd384cfe4e437fbdb211))

## [1.91.1](https://github.com/dryvist/iac-platform/compare/v1.91.0...v1.91.1) (2026-12-19)


### Bug Fixes

* **deploy:** rebuild a locally built service on --restart ([#1004](https://github.com/dryvist/iac-platform/issues/1004)) ([02ac3e1](https://github.com/dryvist/iac-platform/commit/02ac3e18c911d3b5a5dc1c4d3a23cf262d5e11c8))

## [1.91.0](https://github.com/dryvist/iac-platform/compare/v1.90.2...v1.91.0) (2026-12-19)


### Features

* **semaphore:** route catalog scopes by area ([4806427](https://github.com/dryvist/iac-platform/commit/4806427282cb7fb0374a43a29a97a22a7169bef2))

## [1.90.2](https://github.com/dryvist/iac-platform/compare/v1.90.1...v1.90.2) (2026-12-18)


### Bug Fixes

* **backup:** compress the daily database dump and reclaim uncompressed ones ([#1000](https://github.com/dryvist/iac-platform/issues/1000)) ([63ea4cb](https://github.com/dryvist/iac-platform/commit/63ea4cbd0867909c43b1e68a0b543a34503f371b))

## [1.90.1](https://github.com/dryvist/iac-platform/compare/v1.90.0...v1.90.1) (2026-12-18)


### Bug Fixes

* **semaphore:** pass runner environment through env, not nix run flags ([#998](https://github.com/dryvist/iac-platform/issues/998)) ([19716ea](https://github.com/dryvist/iac-platform/commit/19716eab5caebf4a0b338c87a14fb3f71589e212))

## [1.90.0](https://github.com/dryvist/iac-platform/compare/v1.89.0...v1.90.0) (2026-12-17)


### Features

* **semaphore:** add a narrow OpenBao auth-methods template ([#996](https://github.com/dryvist/iac-platform/issues/996)) ([e294ffa](https://github.com/dryvist/iac-platform/commit/e294ffabc43d94aa787a6e0fb28100e486d84e79))


### Bug Fixes

* **semaphore:** give the smarthome-site template a runner ([#995](https://github.com/dryvist/iac-platform/issues/995)) ([3ce22d3](https://github.com/dryvist/iac-platform/commit/3ce22d31f1d364e6d439629448a7caf8cd19bfca))

## [1.89.0](https://github.com/dryvist/iac-platform/compare/v1.88.0...v1.89.0) (2026-12-17)


### Features

* **semaphore:** generate fixed application scopes with the shared runner ([#993](https://github.com/dryvist/iac-platform/issues/993)) ([272c205](https://github.com/dryvist/iac-platform/commit/272c20515958e1a74b00817a956134918c55cf98))

## [1.88.0](https://github.com/dryvist/iac-platform/compare/v1.87.1...v1.88.0) (2026-12-15)


### Features

* **semaphore:** install Node.js and npm for controller-side app uploads ([#990](https://github.com/dryvist/iac-platform/issues/990)) ([13cb1cf](https://github.com/dryvist/iac-platform/commit/13cb1cf4e32f3349461ea903ca691b4cab774a8d))

## [1.87.1](https://github.com/dryvist/iac-platform/compare/v1.87.0...v1.87.1) (2026-12-14)


### Bug Fixes

* **semaphore:** give apps-openbao-rbac a 45-minute rail ([#988](https://github.com/dryvist/iac-platform/issues/988)) ([fce988e](https://github.com/dryvist/iac-platform/commit/fce988e6c7427981f58400bfce6634b5510416b4))

## [1.87.0](https://github.com/dryvist/iac-platform/compare/v1.86.0...v1.87.0) (2026-12-14)


### Features

* **semaphore:** add smarthome Home Assistant template ([#986](https://github.com/dryvist/iac-platform/issues/986)) ([02bb820](https://github.com/dryvist/iac-platform/commit/02bb8203496379ebf428c7f81070b7f5e9982079))

## [1.86.0](https://github.com/dryvist/iac-platform/compare/v1.85.1...v1.86.0) (2026-12-13)


### Features

* **semaphore:** converge the LLM router daily from its deployed ref ([#984](https://github.com/dryvist/iac-platform/issues/984)) ([b25c9a9](https://github.com/dryvist/iac-platform/commit/b25c9a94118a20f2815f9a6a11cdfacba0c0acb8))

## [1.85.1](https://github.com/dryvist/iac-platform/compare/v1.85.0...v1.85.1) (2026-12-13)


### Bug Fixes

* **semaphore:** let nautobot-sync-in take task arguments ([#982](https://github.com/dryvist/iac-platform/issues/982)) ([9c81eec](https://github.com/dryvist/iac-platform/commit/9c81eec43b267845eb90e9859c17a35e7b5dd4ff))

## [1.85.0](https://github.com/dryvist/iac-platform/compare/v1.84.0...v1.85.0) (2026-12-12)


### Features

* **terrakube:** cancel runs left waiting for approval for a day ([#974](https://github.com/dryvist/iac-platform/issues/974)) ([c6044a0](https://github.com/dryvist/iac-platform/commit/c6044a083cd8b8f7bcbde634e4cc045f0b32415e))

## [1.84.0](https://github.com/dryvist/iac-platform/compare/v1.83.0...v1.84.0) (2026-12-12)


### Features

* **semaphore:** add Hermes runtime and config component templates ([#972](https://github.com/dryvist/iac-platform/issues/972)) ([a162583](https://github.com/dryvist/iac-platform/commit/a16258391b39f170b5593bb202224b928146f1ca))

## [1.83.0](https://github.com/dryvist/iac-platform/compare/v1.82.0...v1.83.0) (2026-12-12)


### Features

* **slack-app:** give the agent preset the standard agent scopes, events and agent view ([9205cd4](https://github.com/dryvist/iac-platform/commit/9205cd4b54c3b042ed8989291cbb13ecb4ee6752))
* **slack-app:** give the agent preset the standard agent scopes, events and agent view ([#966](https://github.com/dryvist/iac-platform/issues/966)) ([a2b748a](https://github.com/dryvist/iac-platform/commit/a2b748a6601936b84dddbc6a0cfbd79bb29d789a))


### Bug Fixes

* resolve CI failure (auto-fix attempt 1) ([a6c8851](https://github.com/dryvist/iac-platform/commit/a6c8851be858e0c5f40ce01b841d7a2a4a144125))

## [1.82.0](https://github.com/dryvist/iac-platform/compare/v1.81.0...v1.82.0) (2026-12-09)


### Features

* **slack-app:** add reusable Slack app manifest module ([#962](https://github.com/dryvist/iac-platform/issues/962)) ([239faaa](https://github.com/dryvist/iac-platform/commit/239faaadf2363348b671cd2c0850c7cf86e4c8d4))

## [1.81.0](https://github.com/dryvist/iac-platform/compare/v1.80.0...v1.81.0) (2026-12-09)


### Features

* **semaphore:** schedule daily Grafana plugin mirror sync ([054e37e](https://github.com/dryvist/iac-platform/commit/054e37ea34659fb78a0ee9dc268554d588fe8832))
* **semaphore:** schedule daily Grafana plugin mirror sync ([#963](https://github.com/dryvist/iac-platform/issues/963)) ([6378a5d](https://github.com/dryvist/iac-platform/commit/6378a5d70aa06abc27be8eaf74a15a75197e61c8))
* **terrakube:** add slack-apps workspace ([d4c5be6](https://github.com/dryvist/iac-platform/commit/d4c5be6015bb39a9fcf2aa08fa94da44d91c2b6e))
* **terrakube:** add slack-apps workspace ([#961](https://github.com/dryvist/iac-platform/issues/961)) ([3f0b61b](https://github.com/dryvist/iac-platform/commit/3f0b61bf4c4a3edd738437ed4b57c4e26699f0b7))

## [1.80.0](https://github.com/dryvist/iac-platform/compare/v1.79.0...v1.80.0) (2026-12-08)


### Features

* **semaphore:** run the gpu status post hourly around the clock ([#959](https://github.com/dryvist/iac-platform/issues/959)) ([1912f9c](https://github.com/dryvist/iac-platform/commit/1912f9c34f7bb5a8ccf9db15794a2b4398c65859))

## [1.79.0](https://github.com/dryvist/iac-platform/compare/v1.78.7...v1.79.0) (2026-12-08)


### Features

* **agent:** zcode run j-1fb285033cc750de ([8e70287](https://github.com/dryvist/iac-platform/commit/8e70287795bff4cbcec18dad204bb6dfee71cb2b))


### Bug Fixes

* **semaphore:** give proxmox-guest-snapshot a proxmox limit ([#957](https://github.com/dryvist/iac-platform/issues/957)) ([8e70287](https://github.com/dryvist/iac-platform/commit/8e70287795bff4cbcec18dad204bb6dfee71cb2b))

## [1.78.7](https://github.com/dryvist/iac-platform/compare/v1.78.6...v1.78.7) (2026-12-08)


### Bug Fixes

* **semaphore:** limit proxmox-guest-snapshot to localhost ([#955](https://github.com/dryvist/iac-platform/issues/955)) ([1c5e955](https://github.com/dryvist/iac-platform/commit/1c5e955f3329fde192f0f3285e3984e905f5ec0b))

## [1.78.6](https://github.com/dryvist/iac-platform/compare/v1.78.5...v1.78.6) (2026-12-07)


### Bug Fixes

* **terrakube:** let the seat and release Apps merge restricted jpe-ansible repositories ([#952](https://github.com/dryvist/iac-platform/issues/952)) ([a47b825](https://github.com/dryvist/iac-platform/commit/a47b825ceabe9715ae7f9e4d0a1c25759b8ce83b))

## [1.78.5](https://github.com/dryvist/iac-platform/compare/v1.78.4...v1.78.5) (2026-12-07)


### Bug Fixes

* **compose:** move Terrakube from 2.34.0-beta.9 to stable 2.34.3 ([#950](https://github.com/dryvist/iac-platform/issues/950)) ([fd8366f](https://github.com/dryvist/iac-platform/commit/fd8366fcbd65a24c5522aa79f57c9452ed1b2619))

## [1.78.4](https://github.com/dryvist/iac-platform/compare/v1.78.3...v1.78.4) (2026-12-07)


### Bug Fixes

* **compose:** raise Terrakube API storage timeouts for config uploads ([#948](https://github.com/dryvist/iac-platform/issues/948)) ([18cf54a](https://github.com/dryvist/iac-platform/commit/18cf54a2678e38e39ad134970013723508b31024))

## [1.78.3](https://github.com/dryvist/iac-platform/compare/v1.78.2...v1.78.3) (2026-12-06)


### Bug Fixes

* **scripts:** run bao-approle from homelab-contracts floating v5 ([#946](https://github.com/dryvist/iac-platform/issues/946)) ([6befeab](https://github.com/dryvist/iac-platform/commit/6befeab5368814f8ede968660961ecf95e0664ad))

## [1.78.2](https://github.com/dryvist/iac-platform/compare/v1.78.1...v1.78.2) (2026-12-06)


### Bug Fixes

* **semaphore:** run internal project templates from floating major tags ([#942](https://github.com/dryvist/iac-platform/issues/942)) ([e8ea911](https://github.com/dryvist/iac-platform/commit/e8ea91169c0f40915fed3dd0fa69f7301ff3ece5))

## [1.78.1](https://github.com/dryvist/iac-platform/compare/v1.78.0...v1.78.1) (2026-12-06)


### Bug Fixes

* **semaphore:** leave converge-manual-only guests out of the unscheduled Hermes templates ([#938](https://github.com/dryvist/iac-platform/issues/938)) ([38b1fb1](https://github.com/dryvist/iac-platform/commit/38b1fb1b33fad00af63ca8c63f0287656be2ed31))

## [1.78.0](https://github.com/dryvist/iac-platform/compare/v1.77.0...v1.78.0) (2026-12-06)


### Features

* **semaphore:** add a third weekly Hermes converge wave ([#931](https://github.com/dryvist/iac-platform/issues/931)) ([7e314ac](https://github.com/dryvist/iac-platform/commit/7e314ac92ecef0f44a3c6e65a32d2d6ebb0f0db0))

## [1.77.0](https://github.com/dryvist/iac-platform/compare/v1.76.1...v1.77.0) (2026-12-06)


### Features

* **semaphore:** leave manual-only guests out of the Hermes schedule ([c10cf52](https://github.com/dryvist/iac-platform/commit/c10cf52ae1cd5b492a8d5e977ea6f5d9c7aad851))
* **semaphore:** page failed AI-project tasks through ntfy ([#927](https://github.com/dryvist/iac-platform/issues/927)) ([7e5951d](https://github.com/dryvist/iac-platform/commit/7e5951d0d9177063d8a4447169bb34bdcd1a6e12))
* **semaphore:** run the Hermes converge weekly ([b27d832](https://github.com/dryvist/iac-platform/commit/b27d832dd80d55bf44cce05ac9f5da0024c21f6b))
* **semaphore:** upgrade Hermes weekly in three waves ([3f30f6f](https://github.com/dryvist/iac-platform/commit/3f30f6fb35c869aa0f464495112b8563352b2f52))
* **semaphore:** upgrade Hermes weekly in three waves ([#914](https://github.com/dryvist/iac-platform/issues/914)) ([501d2d1](https://github.com/dryvist/iac-platform/commit/501d2d137ee223d9bdb25fa0cae6ea9c8afafd67))

## [1.76.1](https://github.com/dryvist/iac-platform/compare/v1.76.0...v1.76.1) (2026-12-05)


### Bug Fixes

* **semaphore:** raise the Hermes Agent converge rail to 3600 seconds ([#918](https://github.com/dryvist/iac-platform/issues/918)) ([ffb2572](https://github.com/dryvist/iac-platform/commit/ffb25724bbd910f269a8e820f2c680dbaa340671))

## [1.76.0](https://github.com/dryvist/iac-platform/compare/v1.75.1...v1.76.0) (2026-12-05)


### Features

* **semaphore:** post GPU utilization hourly through the Eastern daytime ([#913](https://github.com/dryvist/iac-platform/issues/913)) ([3d132a5](https://github.com/dryvist/iac-platform/commit/3d132a501b7c3f6626a3325625d94bbf89740e09))


### Bug Fixes

* **semaphore:** run the nightly model campaign on Qwen4-35B-A3B ([#911](https://github.com/dryvist/iac-platform/issues/911)) ([c86edaf](https://github.com/dryvist/iac-platform/commit/c86edaf769f47c27f8cbc5ab063ac3e9feb792be))

## [1.75.1](https://github.com/dryvist/iac-platform/compare/v1.75.0...v1.75.1) (2026-12-05)


### Bug Fixes

* **semaphore:** offer the Qwen4 GPU profile in the profile survey ([#905](https://github.com/dryvist/iac-platform/issues/905)) ([f0cc9a2](https://github.com/dryvist/iac-platform/commit/f0cc9a271b86d3ecda06234c4fe036b7b9739753))

## [1.75.0](https://github.com/dryvist/iac-platform/compare/v1.74.0...v1.75.0) (2026-12-03)


### Features

* **semaphore:** add media group rotation templates ([#891](https://github.com/dryvist/iac-platform/issues/891)) ([7349542](https://github.com/dryvist/iac-platform/commit/734954246b1b0303d8be32c4b6abfc2795b38594))

## [1.74.0](https://github.com/dryvist/iac-platform/compare/v1.73.0...v1.74.0) (2026-11-29)


### Features

* **semaphore:** add the ai-tags template that runs only the tags named at launch ([#861](https://github.com/dryvist/iac-platform/issues/861)) ([0b5f817](https://github.com/dryvist/iac-platform/commit/0b5f817503e78ed4344aa8413e56ae34cf5a7a30))
* **semaphore:** add the apps-tags tags-only template ([#867](https://github.com/dryvist/iac-platform/issues/867)) ([99aa0e0](https://github.com/dryvist/iac-platform/commit/99aa0e04a07a2f1c30502fecca2bfdf66c3461ab))

## [1.73.0](https://github.com/dryvist/iac-platform/compare/v1.72.0...v1.73.0) (2026-11-27)


### Features

* **terrakube:** add an optional clerk team and approval template ([#829](https://github.com/dryvist/iac-platform/issues/829)) ([9e2fb08](https://github.com/dryvist/iac-platform/commit/9e2fb084d9a180b24c4c9b839945bc6d191d8b7c))

## [1.72.0](https://github.com/dryvist/iac-platform/compare/v1.71.0...v1.72.0) (2026-11-27)


### Features

* **agent:** zcode run j-23f4fec3fa800400 ([5efd9a9](https://github.com/dryvist/iac-platform/commit/5efd9a9fbd23727e2b8b9048139594011329611e))
* **semaphore:** add the Splunk search head template ([#825](https://github.com/dryvist/iac-platform/issues/825)) ([5efd9a9](https://github.com/dryvist/iac-platform/commit/5efd9a9fbd23727e2b8b9048139594011329611e))

## [1.71.0](https://github.com/dryvist/iac-platform/compare/v1.70.2...v1.71.0) (2026-11-27)


### Features

* **semaphore:** task_runner-only converge agent user and token ([#792](https://github.com/dryvist/iac-platform/issues/792)) ([9a037f9](https://github.com/dryvist/iac-platform/commit/9a037f9e8bf27d939531159a6e35044edf5e879c))

## [1.70.2](https://github.com/dryvist/iac-platform/compare/v1.70.1...v1.70.2) (2026-11-27)


### Bug Fixes

* **semaphore:** deploy ansible-splunk v0.128.2 ([#812](https://github.com/dryvist/iac-platform/issues/812)) ([5d70c0c](https://github.com/dryvist/iac-platform/commit/5d70c0c26dfffb43f64b3da3f7e008c7c22740a8))

## [1.70.1](https://github.com/dryvist/iac-platform/compare/v1.70.0...v1.70.1) (2026-11-26)


### Bug Fixes

* deploy ansible-splunk v0.128.0 ([#808](https://github.com/dryvist/iac-platform/issues/808)) ([b986cc5](https://github.com/dryvist/iac-platform/commit/b986cc5896af8c658f18d7c1dfaf0d6dc67ac30a))

## [1.70.0](https://github.com/dryvist/iac-platform/compare/v1.69.0...v1.70.0) (2026-11-26)


### Features

* **semaphore:** add an apps object-store repair template ([#802](https://github.com/dryvist/iac-platform/issues/802)) ([cffa4e1](https://github.com/dryvist/iac-platform/commit/cffa4e11892ca1c5748021e95c4edf1c1078fe2c))

## [1.69.0](https://github.com/dryvist/iac-platform/compare/v1.68.2...v1.69.0) (2026-11-26)


### Features

* **semaphore:** run the gbench nightly recipe in the model campaign ([#794](https://github.com/dryvist/iac-platform/issues/794)) ([b3a4961](https://github.com/dryvist/iac-platform/commit/b3a4961bac83e108e2d9570b6e3f582330ed0b52))

## [1.68.2](https://github.com/dryvist/iac-platform/compare/v1.68.1...v1.68.2) (2026-11-25)


### Bug Fixes

* **semaphore:** give the Hermes crons template a 1200-second rail ([#788](https://github.com/dryvist/iac-platform/issues/788)) ([b43ed61](https://github.com/dryvist/iac-platform/commit/b43ed617a18680d1702ddeba91bc64d4d5815881))

## [1.68.1](https://github.com/dryvist/iac-platform/compare/v1.68.0...v1.68.1) (2026-11-24)


### Bug Fixes

* **semaphore:** run the status posts once a day instead of every hour ([b49bfa8](https://github.com/dryvist/iac-platform/commit/b49bfa8fbcd78f5f7886e8c110383debb180a406))
* **semaphore:** run the status posts once a day instead of every hour ([#776](https://github.com/dryvist/iac-platform/issues/776)) ([2fc58ac](https://github.com/dryvist/iac-platform/commit/2fc58acaa38246b5bb9e58d1a7f9d85b71f8fccf))

## [1.68.0](https://github.com/dryvist/iac-platform/compare/v1.67.1...v1.68.0) (2026-11-23)


### Features

* **semaphore:** advertise gbench suites and config names ([#770](https://github.com/dryvist/iac-platform/issues/770)) ([e7966aa](https://github.com/dryvist/iac-platform/commit/e7966aa631e95be261e50af2b697f96c18205692))

## [1.67.1](https://github.com/dryvist/iac-platform/compare/v1.67.0...v1.67.1) (2026-11-23)


### Bug Fixes

* **semaphore:** 3600-second rail for the apps-vikunja templates ([#734](https://github.com/dryvist/iac-platform/issues/734)) ([dbc80f6](https://github.com/dryvist/iac-platform/commit/dbc80f65d46c43860f13bb73e27c1d2c571a8add))

## [1.67.0](https://github.com/dryvist/iac-platform/compare/v1.66.0...v1.67.0) (2026-11-22)


### Features

* **terrakube:** declare the merge bypass input of the tofu-github workspaces ([#747](https://github.com/dryvist/iac-platform/issues/747)) ([700ef61](https://github.com/dryvist/iac-platform/commit/700ef6134012ca7dcfd3ff4dd1d7343a382a4183))

## [1.66.0](https://github.com/dryvist/iac-platform/compare/v1.65.1...v1.66.0) (2026-11-22)


### Features

* **semaphore:** enable the pr-reconcile-dispatch schedule ([#751](https://github.com/dryvist/iac-platform/issues/751)) ([21e5559](https://github.com/dryvist/iac-platform/commit/21e55598c42fc67e0c306de0d12cfa205e7c5dcd))

## [1.65.1](https://github.com/dryvist/iac-platform/compare/v1.65.0...v1.65.1) (2026-11-22)


### Bug Fixes

* **semaphore:** 2400-second rail for the apps-github-runner template ([#731](https://github.com/dryvist/iac-platform/issues/731)) ([b94021a](https://github.com/dryvist/iac-platform/commit/b94021ab1e44a66828555807e0a4e08488128bb3))

## [1.65.0](https://github.com/dryvist/iac-platform/compare/v1.64.0...v1.65.0) (2026-11-21)


### Features

* **semaphore:** converge the runner hosts after each AppRole rotation ([#721](https://github.com/dryvist/iac-platform/issues/721)) ([058f5aa](https://github.com/dryvist/iac-platform/commit/058f5aa01b44c124527bd012111e881e4bc41719))

## [1.64.0](https://github.com/dryvist/iac-platform/compare/v1.63.1...v1.64.0) (2026-11-21)


### Features

* **semaphore:** add the apps-github-runner-audit template ([#713](https://github.com/dryvist/iac-platform/issues/713)) ([87506d9](https://github.com/dryvist/iac-platform/commit/87506d9a2b4cc60671b1f2966791091500206d63))

## [1.63.1](https://github.com/dryvist/iac-platform/compare/v1.63.0...v1.63.1) (2026-11-21)


### Bug Fixes

* **semaphore:** give ai-site and apps-zammad an 1800-second rail ([#700](https://github.com/dryvist/iac-platform/issues/700)) ([6c3ec49](https://github.com/dryvist/iac-platform/commit/6c3ec49293e816ee68ffdf3c1f48f684d158394e))

## [1.63.0](https://github.com/dryvist/iac-platform/compare/v1.62.0...v1.63.0) (2026-11-20)


### Features

* **semaphore:** schedule the GPU status post at minutes 7 and 37 ([#693](https://github.com/dryvist/iac-platform/issues/693)) ([caa7ffd](https://github.com/dryvist/iac-platform/commit/caa7ffd5d364c52827f4f1bdddd62c4e438c9726))

## [1.62.0](https://github.com/dryvist/iac-platform/compare/v1.61.2...v1.62.0) (2026-11-20)


### Features

* **semaphore:** add one status-post template and schedule per post ([#685](https://github.com/dryvist/iac-platform/issues/685)) ([124a353](https://github.com/dryvist/iac-platform/commit/124a353537a3eb45d736efadd767dbeb2d069fe9))

## [1.61.2](https://github.com/dryvist/iac-platform/compare/v1.61.1...v1.61.2) (2026-11-20)


### Bug Fixes

* **semaphore:** give proxmox-ssh-ca-trust a 3600-second rail ([d628a2b](https://github.com/dryvist/iac-platform/commit/d628a2bab1c8ac1fb2750f21047be64a9981a291))

## [1.61.1](https://github.com/dryvist/iac-platform/compare/v1.61.0...v1.61.1) (2026-11-18)


### Bug Fixes

* **semaphore:** point the ansible-splunk repository at jpe-ansible ([7f86c51](https://github.com/dryvist/iac-platform/commit/7f86c515ba41092e394f5dca82ee0faa5720175e))
* **semaphore:** point the ansible-splunk repository at jpe-ansible ([#669](https://github.com/dryvist/iac-platform/issues/669)) ([861646c](https://github.com/dryvist/iac-platform/commit/861646cf707371c8a49db386177bf2e0b891a662))

## [1.61.0](https://github.com/dryvist/iac-platform/compare/v1.60.0...v1.61.0) (2026-11-16)


### Features

* **semaphore:** run the model campaign every 6 hours ([#657](https://github.com/dryvist/iac-platform/issues/657)) ([b93c35a](https://github.com/dryvist/iac-platform/commit/b93c35a6d206ea41f91cbe8144fabb32c3a43d85))

## [1.60.0](https://github.com/dryvist/iac-platform/compare/v1.59.1...v1.60.0) (2026-11-16)


### Features

* **semaphore:** allow two concurrent apps project tasks ([#656](https://github.com/dryvist/iac-platform/issues/656)) ([5aaff5e](https://github.com/dryvist/iac-platform/commit/5aaff5eef684155c5e813e53ebd267dafb6a7001))

## [1.59.1](https://github.com/dryvist/iac-platform/compare/v1.59.0...v1.59.1) (2026-11-15)


### Bug Fixes

* **semaphore:** converge the package caches in apps-baseline-lxc ([#636](https://github.com/dryvist/iac-platform/issues/636)) ([50d5cdb](https://github.com/dryvist/iac-platform/commit/50d5cdb552ad471fcd458a51015196441adc2aa5))

## [1.59.0](https://github.com/dryvist/iac-platform/compare/v1.58.0...v1.59.0) (2026-11-15)


### Features

* **terrakube:** set recurring_jobs_enabled on the Semaphore workspace ([#630](https://github.com/dryvist/iac-platform/issues/630)) ([22a717e](https://github.com/dryvist/iac-platform/commit/22a717e8e11bbd295df362d2b1bef18689e88f4a))

## [1.58.0](https://github.com/dryvist/iac-platform/compare/v1.57.1...v1.58.0) (2026-11-15)


### Features

* **agent:** zcode run j-793e5ae700a66daf ([a1a6a3f](https://github.com/dryvist/iac-platform/commit/a1a6a3f12cd14d0a94e5c5d2892ee78ca21de748))
* **semaphore:** run the SSH CA trust play on the Proxmox nodes daily ([#627](https://github.com/dryvist/iac-platform/issues/627)) ([a1a6a3f](https://github.com/dryvist/iac-platform/commit/a1a6a3f12cd14d0a94e5c5d2892ee78ca21de748))

## [1.57.1](https://github.com/dryvist/iac-platform/compare/v1.57.0...v1.57.1) (2026-11-14)


### Bug Fixes

* **deps:** resolve homelab-contracts from jpe-ansible ([#611](https://github.com/dryvist/iac-platform/issues/611)) ([b63d11d](https://github.com/dryvist/iac-platform/commit/b63d11dbd7200e382a5f051e511ebaa34d48560d))

## [1.57.0](https://github.com/dryvist/iac-platform/compare/v1.56.1...v1.57.0) (2026-11-14)


### Features

* **semaphore:** give the model campaign template a 55-minute task allowance ([#601](https://github.com/dryvist/iac-platform/issues/601)) ([9b327f3](https://github.com/dryvist/iac-platform/commit/9b327f3324da91b35e5a741d9c27489a5a9844b1))

## [1.56.1](https://github.com/dryvist/iac-platform/compare/v1.56.0...v1.56.1) (2026-11-14)


### Bug Fixes

* **semaphore:** keep campaign result envelopes on the runner data volume ([#596](https://github.com/dryvist/iac-platform/issues/596)) ([4893dbf](https://github.com/dryvist/iac-platform/commit/4893dbf493a7a7c4fc5c4912506b85902ed70bab))

## [1.56.0](https://github.com/dryvist/iac-platform/compare/v1.55.0...v1.56.0) (2026-11-14)


### Features

* **semaphore:** write campaign result envelopes to a directory ([#594](https://github.com/dryvist/iac-platform/issues/594)) ([fd11cfd](https://github.com/dryvist/iac-platform/commit/fd11cfd5274567b5947f4740378779c23916c8b9))

## [1.55.0](https://github.com/dryvist/iac-platform/compare/v1.54.2...v1.55.0) (2026-11-14)


### Features

* **agent:** zcode run j-ea99b0d12a10966a ([5fad6fa](https://github.com/dryvist/iac-platform/commit/5fad6fa0f383919cebbf8118b1cdea1485c2c99b))
* **semaphore:** declare the hourly status job, disabled by default ([#592](https://github.com/dryvist/iac-platform/issues/592)) ([5fad6fa](https://github.com/dryvist/iac-platform/commit/5fad6fa0f383919cebbf8118b1cdea1485c2c99b))

## [1.54.2](https://github.com/dryvist/iac-platform/compare/v1.54.1...v1.54.2) (2026-11-14)


### Bug Fixes

* **semaphore:** build the model campaign endpoint from the proxied host name ([ddf3852](https://github.com/dryvist/iac-platform/commit/ddf38523cf5c73f186ca373fa185e5251ed07626))
* **semaphore:** update the endpoint argument of the scheduled model campaign ([#589](https://github.com/dryvist/iac-platform/issues/589)) ([ddf3852](https://github.com/dryvist/iac-platform/commit/ddf38523cf5c73f186ca373fa185e5251ed07626))

## [1.54.1](https://github.com/dryvist/iac-platform/compare/v1.54.0...v1.54.1) (2026-11-14)


### Bug Fixes

* **semaphore:** disable the pr-reconcile-dispatch schedule ([#571](https://github.com/dryvist/iac-platform/issues/571)) ([24d1941](https://github.com/dryvist/iac-platform/commit/24d1941b68bf9cd8e794cbe255db6786f58b8186))

## [1.54.0](https://github.com/dryvist/iac-platform/compare/v1.53.0...v1.54.0) (2026-11-14)


### Features

* **semaphore:** schedule the workflow dispatch playbook ([#567](https://github.com/dryvist/iac-platform/issues/567)) ([0d8ccb6](https://github.com/dryvist/iac-platform/commit/0d8ccb6117f239e3503c784825890c616517a966))

## [1.53.0](https://github.com/dryvist/iac-platform/compare/v1.52.0...v1.53.0) (2026-11-12)


### Features

* **semaphore:** schedule tau2 benchmark runs on two lanes ([#554](https://github.com/dryvist/iac-platform/issues/554)) ([d59cccc](https://github.com/dryvist/iac-platform/commit/d59cccc6219c68707f631c90b97ef34e961a1374))

## [1.52.0](https://github.com/dryvist/iac-platform/compare/v1.51.0...v1.52.0) (2026-11-12)


### Features

* **semaphore:** give splunk-site the 60-minute task allowance ([#547](https://github.com/dryvist/iac-platform/issues/547)) ([670d883](https://github.com/dryvist/iac-platform/commit/670d883c2bbf36c9acf3a0a0861e4c7bd964d3aa))

## [1.51.0](https://github.com/dryvist/iac-platform/compare/v1.50.0...v1.51.0) (2026-11-12)


### Features

* **semaphore:** run the model campaign hourly ([#543](https://github.com/dryvist/iac-platform/issues/543)) ([89b0bd8](https://github.com/dryvist/iac-platform/commit/89b0bd8c00e20c15173ca9339db2910873d9c41e))

## [1.50.0](https://github.com/dryvist/iac-platform/compare/v1.49.1...v1.50.0) (2026-11-12)


### Features

* **semaphore:** add the OpenBao install phase template ([#539](https://github.com/dryvist/iac-platform/issues/539)) ([d7c73da](https://github.com/dryvist/iac-platform/commit/d7c73da7eda23cbac60761e87aaf8061826d9c95))

## [1.49.1](https://github.com/dryvist/iac-platform/compare/v1.49.0...v1.49.1) (2026-11-12)


### Bug Fixes

* **semaphore:** set rail_sec on the KV seed template ([#536](https://github.com/dryvist/iac-platform/issues/536)) ([cf5d040](https://github.com/dryvist/iac-platform/commit/cf5d040f899975400bfdc7bc920fede290e62b74))

## [1.49.0](https://github.com/dryvist/iac-platform/compare/v1.48.0...v1.49.0) (2026-11-12)


### Features

* **semaphore:** add the OpenBao KV seed phase template ([#533](https://github.com/dryvist/iac-platform/issues/533)) ([d57b411](https://github.com/dryvist/iac-platform/commit/d57b41189b6108d817666def6f8ae99624add027))

## [1.48.0](https://github.com/dryvist/iac-platform/compare/v1.47.0...v1.48.0) (2026-11-11)


### Features

* **semaphore:** add the Hugging Face CLI to the runner image ([#523](https://github.com/dryvist/iac-platform/issues/523)) ([a2f2363](https://github.com/dryvist/iac-platform/commit/a2f2363c4c04c7d5429d0b7f7d5552ca2fa199f9))

## [1.47.0](https://github.com/dryvist/iac-platform/compare/v1.46.0...v1.47.0) (2026-11-11)


### Features

* **semaphore:** add the apps-openhands template ([#521](https://github.com/dryvist/iac-platform/issues/521)) ([5538dff](https://github.com/dryvist/iac-platform/commit/5538dff0719e3d09cab5ca4ae1f5b0d61e79fc9d))

## [1.46.0](https://github.com/dryvist/iac-platform/compare/v1.45.0...v1.46.0) (2026-11-10)


### Features

* **semaphore:** add the GPU container trial and model trial templates ([#517](https://github.com/dryvist/iac-platform/issues/517)) ([73d251b](https://github.com/dryvist/iac-platform/commit/73d251b600454d8b4277bf337575b78b11ae4c75))

## [1.45.0](https://github.com/dryvist/iac-platform/compare/v1.44.0...v1.45.0) (2026-11-09)


### Features

* **agent:** autonomous zcode run j-ab08c784ce4d7dbb ([#513](https://github.com/dryvist/iac-platform/issues/513)) ([fb3b579](https://github.com/dryvist/iac-platform/commit/fb3b5793c6b00f4c211ca1ba93bd1b1141a7f1ef))
* **agent:** zcode run j-ab08c784ce4d7dbb ([fb3b579](https://github.com/dryvist/iac-platform/commit/fb3b5793c6b00f4c211ca1ba93bd1b1141a7f1ef))

## [1.44.0](https://github.com/dryvist/iac-platform/compare/v1.43.0...v1.44.0) (2026-11-08)


### Features

* **semaphore:** give apps-media the full task rail ([#492](https://github.com/dryvist/iac-platform/issues/492)) ([354fbd4](https://github.com/dryvist/iac-platform/commit/354fbd41e5060eea7a3f3ebf432802817e89924c))

## [1.43.0](https://github.com/dryvist/iac-platform/compare/v1.42.2...v1.43.0) (2026-11-07)


### Features

* **semaphore:** add OpenBao RBAC and AppRole-config phase templates ([#479](https://github.com/dryvist/iac-platform/issues/479)) ([6c9f332](https://github.com/dryvist/iac-platform/commit/6c9f3323e1556031812205548872d8bfda4782f1))

## [1.42.2](https://github.com/dryvist/iac-platform/compare/v1.42.1...v1.42.2) (2026-11-05)


### Bug Fixes

* **semaphore:** drop the apps-youtrack template ([#449](https://github.com/dryvist/iac-platform/issues/449)) ([c01dcae](https://github.com/dryvist/iac-platform/commit/c01dcae6d91696e37e705917b6b6bda52a2449bb))

## [1.42.1](https://github.com/dryvist/iac-platform/compare/v1.42.0...v1.42.1) (2026-11-05)


### Bug Fixes

* **semaphore:** build no develop twin for two new templates ([#447](https://github.com/dryvist/iac-platform/issues/447)) ([c417197](https://github.com/dryvist/iac-platform/commit/c417197e1e9d0202d1d85b9b41734db486bb049a))

## [1.42.0](https://github.com/dryvist/iac-platform/compare/v1.41.0...v1.42.0) (2026-11-05)


### Features

* **semaphore:** add the apps-youtrack template ([#445](https://github.com/dryvist/iac-platform/issues/445)) ([96437a0](https://github.com/dryvist/iac-platform/commit/96437a01fca31745276ff8d35665bfd1ca578763))

## [1.41.0](https://github.com/dryvist/iac-platform/compare/v1.40.1...v1.41.0) (2026-11-04)


### Features

* **semaphore:** schedule apps-leantime and proxmox-oci-app-upgrade on Saturdays ([4a9d227](https://github.com/dryvist/iac-platform/commit/4a9d22753f882ef51565623ec171834634cc8835))
* **semaphore:** schedule Saturday Leantime converge and OCI app upgrade ([#442](https://github.com/dryvist/iac-platform/issues/442)) ([4a9d227](https://github.com/dryvist/iac-platform/commit/4a9d22753f882ef51565623ec171834634cc8835))

## [1.40.1](https://github.com/dryvist/iac-platform/compare/v1.40.0...v1.40.1) (2026-11-04)


### Bug Fixes

* deploy ansible-secrets-management v0.66.1 ([#432](https://github.com/dryvist/iac-platform/issues/432)) ([11b3dfd](https://github.com/dryvist/iac-platform/commit/11b3dfdab372ffd9a937e6048eed83aed7cba141))

## [1.40.0](https://github.com/dryvist/iac-platform/compare/v1.39.5...v1.40.0) (2026-11-03)


### Features

* allow gated targeted applies ([#430](https://github.com/dryvist/iac-platform/issues/430)) ([eb74393](https://github.com/dryvist/iac-platform/commit/eb743939928e49a4e450cb900b6a5c39317037a0))

## [1.39.5](https://github.com/dryvist/iac-platform/compare/v1.39.4...v1.39.5) (2026-11-03)


### Bug Fixes

* deploy ansible-proxmox-ai v2.13.1 ([#428](https://github.com/dryvist/iac-platform/issues/428)) ([79f4493](https://github.com/dryvist/iac-platform/commit/79f4493a1c1800c5c97ddc64b55b1ca5bdc48ea1))

## [1.39.4](https://github.com/dryvist/iac-platform/compare/v1.39.3...v1.39.4) (2026-11-02)


### Bug Fixes

* deploy ansible-splunk v0.112.1 ([#425](https://github.com/dryvist/iac-platform/issues/425)) ([f197fec](https://github.com/dryvist/iac-platform/commit/f197fecff432acd24eb177d35ad6002afa3891ba))

## [1.39.3](https://github.com/dryvist/iac-platform/compare/v1.39.2...v1.39.3) (2026-11-02)


### Bug Fixes

* **semaphore:** pass -i localhost, to the OpenBao rotate and seed templates ([#423](https://github.com/dryvist/iac-platform/issues/423)) ([d5c13da](https://github.com/dryvist/iac-platform/commit/d5c13daf6fa596d71813e60ca9702312dc066cbb))

## [1.39.2](https://github.com/dryvist/iac-platform/compare/v1.39.1...v1.39.2) (2026-11-02)


### Bug Fixes

* deploy ansible-splunk v0.111.2 ([#421](https://github.com/dryvist/iac-platform/issues/421)) ([e7bd18f](https://github.com/dryvist/iac-platform/commit/e7bd18f2d11bbb97c87cd5fd06fa05e1f2b4c694))

## [1.39.1](https://github.com/dryvist/iac-platform/compare/v1.39.0...v1.39.1) (2026-11-02)


### Bug Fixes

* deploy ansible-splunk v0.111.1 ([#419](https://github.com/dryvist/iac-platform/issues/419)) ([afd77b6](https://github.com/dryvist/iac-platform/commit/afd77b6356b3c8699347b55a9db4c6f275db5aaf))

## [1.39.0](https://github.com/dryvist/iac-platform/compare/v1.38.1...v1.39.0) (2026-11-02)


### Features

* **semaphore:** add the ai-laya-heldout template with a 540-second rail ([#417](https://github.com/dryvist/iac-platform/issues/417)) ([8c5a5e2](https://github.com/dryvist/iac-platform/commit/8c5a5e2a069deac715eeabe514edd1e46539b431))

## [1.38.1](https://github.com/dryvist/iac-platform/compare/v1.38.0...v1.38.1) (2026-11-02)


### Bug Fixes

* **semaphore:** unschedule the Laya fine-tune collect template ([#414](https://github.com/dryvist/iac-platform/issues/414)) ([77eb439](https://github.com/dryvist/iac-platform/commit/77eb4396dbeb8f739d1ac1900e379aaff9ec49b6))

## [1.38.0](https://github.com/dryvist/iac-platform/compare/v1.37.0...v1.38.0) (2026-11-02)


### Features

* **semaphore:** schedule Laya fine-tune collection ([#412](https://github.com/dryvist/iac-platform/issues/412)) ([6822d2e](https://github.com/dryvist/iac-platform/commit/6822d2ee1dde897108a45a39cabe4ed472ad0d77))

## [1.37.0](https://github.com/dryvist/iac-platform/compare/v1.36.1...v1.37.0) (2026-11-02)


### Features

* **semaphore:** schedule a nightly lm-eval quality campaign ([#409](https://github.com/dryvist/iac-platform/issues/409)) ([7ac5185](https://github.com/dryvist/iac-platform/commit/7ac51856cc6574ae763a2f5ce220307fb94796a1))

## [1.36.1](https://github.com/dryvist/iac-platform/compare/v1.36.0...v1.36.1) (2026-11-01)


### Bug Fixes

* **semaphore:** pin ansible-secrets-management to v0.53.0 ([#407](https://github.com/dryvist/iac-platform/issues/407)) ([125e3a0](https://github.com/dryvist/iac-platform/commit/125e3a045cb85d1b98b7d3998177066bb7a2bc63))

## [1.36.0](https://github.com/dryvist/iac-platform/compare/v1.35.0...v1.36.0) (2026-11-01)


### Features

* **semaphore:** offer the Dify eval instance in the specialist-eval template ([#405](https://github.com/dryvist/iac-platform/issues/405)) ([0f066b9](https://github.com/dryvist/iac-platform/commit/0f066b9cb8108be6b87e8126536625e9e0f6c654))

## [1.35.0](https://github.com/dryvist/iac-platform/compare/v1.34.1...v1.35.0) (2026-11-01)


### Features

* **semaphore:** add the specialist-eval template ([#402](https://github.com/dryvist/iac-platform/issues/402)) ([4ae124b](https://github.com/dryvist/iac-platform/commit/4ae124b3e14d09b81cd37e8831be52f86ea04f86))

## [1.34.1](https://github.com/dryvist/iac-platform/compare/v1.34.0...v1.34.1) (2026-10-31)


### Bug Fixes

* **semaphore:** pin the runner OpenBao CLI to 2.7.2 and track it ([#399](https://github.com/dryvist/iac-platform/issues/399)) ([11b68c9](https://github.com/dryvist/iac-platform/commit/11b68c9acb0768b6f412562bee68aededb69159c))

## [1.34.0](https://github.com/dryvist/iac-platform/compare/v1.33.0...v1.34.0) (2026-10-31)


### Features

* **semaphore:** split the weekly apps upgrade into per-wave templates ([#397](https://github.com/dryvist/iac-platform/issues/397)) ([c46a8dd](https://github.com/dryvist/iac-platform/commit/c46a8dd2f748ce618aebd75f2a15a5ea9dee6109))

## [1.33.0](https://github.com/dryvist/iac-platform/compare/v1.32.1...v1.33.0) (2026-10-29)


### Features

* **semaphore:** add narrow Proxmox timer templates ([#393](https://github.com/dryvist/iac-platform/issues/393)) ([28b753b](https://github.com/dryvist/iac-platform/commit/28b753b911f5b7cc8cdab45eb75907e9709946f3))

## [1.32.1](https://github.com/dryvist/iac-platform/compare/v1.32.0...v1.32.1) (2026-10-28)


### Bug Fixes

* deploy ansible-splunk v0.107.0 ([#389](https://github.com/dryvist/iac-platform/issues/389)) ([81a71c1](https://github.com/dryvist/iac-platform/commit/81a71c11d0f4b7f5cd5511bb55914bbea3a648c6))

## [1.32.0](https://github.com/dryvist/iac-platform/compare/v1.31.5...v1.32.0) (2026-10-27)


### Features

* **semaphore:** run weekly upgrades Saturday 06:40-06:50 UTC ([#386](https://github.com/dryvist/iac-platform/issues/386)) ([edc2b59](https://github.com/dryvist/iac-platform/commit/edc2b59a3dd1ef0d651f0bb7b3cbadd5395a4841))

## [1.31.5](https://github.com/dryvist/iac-platform/compare/v1.31.4...v1.31.5) (2026-10-27)


### Bug Fixes

* **terrakube:** limit per-org bypass apps to apps installed in each org ([#384](https://github.com/dryvist/iac-platform/issues/384)) ([2a5b28a](https://github.com/dryvist/iac-platform/commit/2a5b28a3dfb9ba0c6159d7eda8d81419e3ead906))

## [1.31.4](https://github.com/dryvist/iac-platform/compare/v1.31.3...v1.31.4) (2026-10-27)


### Bug Fixes

* **terrakube:** disable dryvist-only policies in per-org tofu-github workspaces ([#382](https://github.com/dryvist/iac-platform/issues/382)) ([7de48ea](https://github.com/dryvist/iac-platform/commit/7de48ea4c2226fb58fdc15d673ae24e2da7adfce))

## [1.31.3](https://github.com/dryvist/iac-platform/compare/v1.31.2...v1.31.3) (2026-10-26)


### Bug Fixes

* deploy ansible-splunk v0.103.3 ([#378](https://github.com/dryvist/iac-platform/issues/378)) ([e3c9796](https://github.com/dryvist/iac-platform/commit/e3c9796bc2979c960d52ea6a4f3db33a6336fe11))

## [1.31.2](https://github.com/dryvist/iac-platform/compare/v1.31.1...v1.31.2) (2026-10-25)


### Bug Fixes

* **semaphore:** set the server-layer flag on the Nautobot backup entry ([#376](https://github.com/dryvist/iac-platform/issues/376)) ([3d85093](https://github.com/dryvist/iac-platform/commit/3d850938da9cd4c328372cac47b21b1df757fe62))

## [1.31.1](https://github.com/dryvist/iac-platform/compare/v1.31.0...v1.31.1) (2026-10-25)


### Bug Fixes

* **semaphore:** run ansible-secrets-management templates at v0.44.1 ([#374](https://github.com/dryvist/iac-platform/issues/374)) ([845bb5f](https://github.com/dryvist/iac-platform/commit/845bb5f7c7e4f9f306b68b32e76b8a3566eeecca))

## [1.31.0](https://github.com/dryvist/iac-platform/compare/v1.30.0...v1.31.0) (2026-10-25)


### Features

* **semaphore:** add a template for the Nautobot backup units ([#371](https://github.com/dryvist/iac-platform/issues/371)) ([6cd6936](https://github.com/dryvist/iac-platform/commit/6cd6936c7585f28a766096ee2e943da63ab59c4a))


### Bug Fixes

* deploy ansible-splunk v0.103.2 ([#372](https://github.com/dryvist/iac-platform/issues/372)) ([3c46abd](https://github.com/dryvist/iac-platform/commit/3c46abd867da0cd7d9005c518802517a87ec2bf5))

## [1.30.0](https://github.com/dryvist/iac-platform/compare/v1.29.0...v1.30.0) (2026-10-25)


### Features

* **semaphore:** run the Homebox feed from the develop ref too ([#369](https://github.com/dryvist/iac-platform/issues/369)) ([04b315b](https://github.com/dryvist/iac-platform/commit/04b315bc9ff8154644d49cb0648905954273e4fe))

## [1.29.0](https://github.com/dryvist/iac-platform/compare/v1.28.0...v1.29.0) (2026-10-25)


### Features

* **semaphore:** add the Homebox feed template ([#367](https://github.com/dryvist/iac-platform/issues/367)) ([4e41b17](https://github.com/dryvist/iac-platform/commit/4e41b17b9356298bb525bbacbd2db069bb3998dd))

## [1.28.0](https://github.com/dryvist/iac-platform/compare/v1.27.8...v1.28.0) (2026-10-25)


### Features

* **semaphore:** add the read-only hardware-facts template ([#365](https://github.com/dryvist/iac-platform/issues/365)) ([7592669](https://github.com/dryvist/iac-platform/commit/7592669d0fac02fcbbaa1ef96c8e9b938f96ea4d))

## [1.27.8](https://github.com/dryvist/iac-platform/compare/v1.27.7...v1.27.8) (2026-10-24)


### Bug Fixes

* deploy ansible-splunk v0.103.0 ([#361](https://github.com/dryvist/iac-platform/issues/361)) ([16207b6](https://github.com/dryvist/iac-platform/commit/16207b6dcc6b200d9711a1aa1a0cd08968b99a6c))

## [1.27.7](https://github.com/dryvist/iac-platform/compare/v1.27.6...v1.27.7) (2026-10-24)


### Bug Fixes

* **deps:** pin ansible-splunk to v0.102.1 ([#359](https://github.com/dryvist/iac-platform/issues/359)) ([0b8a679](https://github.com/dryvist/iac-platform/commit/0b8a679522a937b5ab31c61d0b875d4dd6bbe4ae))

## [1.27.6](https://github.com/dryvist/iac-platform/compare/v1.27.5...v1.27.6) (2026-10-24)


### Bug Fixes

* give the LXC baseline template a 3600 s rail ([#355](https://github.com/dryvist/iac-platform/issues/355)) ([a03c596](https://github.com/dryvist/iac-platform/commit/a03c5960916eddef05d11bcf352b41aa7ffce858))

## [1.27.5](https://github.com/dryvist/iac-platform/compare/v1.27.4...v1.27.5) (2026-10-23)


### Bug Fixes

* publish the repository clone URL to Semaphore runs ([#353](https://github.com/dryvist/iac-platform/issues/353)) ([c22ddcc](https://github.com/dryvist/iac-platform/commit/c22ddcc1d171cb15be6c890d054e03c659ed5a5a))

## [1.27.4](https://github.com/dryvist/iac-platform/compare/v1.27.3...v1.27.4) (2026-10-23)


### Bug Fixes

* set apps-site task rail ([#351](https://github.com/dryvist/iac-platform/issues/351)) ([667a15b](https://github.com/dryvist/iac-platform/commit/667a15bf798e41db229beda98072104842245216))

## [1.27.3](https://github.com/dryvist/iac-platform/compare/v1.27.2...v1.27.3) (2026-10-23)


### Bug Fixes

* pin apps repository to main ([#349](https://github.com/dryvist/iac-platform/issues/349)) ([a9655ab](https://github.com/dryvist/iac-platform/commit/a9655ab906d90ca01b01fa8ac9fa652060f983d3))

## [1.27.2](https://github.com/dryvist/iac-platform/compare/v1.27.1...v1.27.2) (2026-10-23)


### Bug Fixes

* remove RunsOn plan artifact variable ([#346](https://github.com/dryvist/iac-platform/issues/346)) ([870d5c1](https://github.com/dryvist/iac-platform/commit/870d5c1a8bf6d9c7593dcf7be71104e22dc2474d))

## [1.27.1](https://github.com/dryvist/iac-platform/compare/v1.27.0...v1.27.1) (2026-10-23)


### Bug Fixes

* **compose:** allow the Terrakube API to dispatch to the private executor ([#343](https://github.com/dryvist/iac-platform/issues/343)) ([782ff04](https://github.com/dryvist/iac-platform/commit/782ff04cc4047d9d2e6ebbe8439c06b2919ea7d0))

## [1.27.0](https://github.com/dryvist/iac-platform/compare/v1.26.3...v1.27.0) (2026-10-23)


### Features

* **terrakube:** preserve plan-built artifacts for apply ([#339](https://github.com/dryvist/iac-platform/issues/339)) ([046e772](https://github.com/dryvist/iac-platform/commit/046e772ff423af6a3dbd1d18ca1b2464212f5405))

## [1.26.3](https://github.com/dryvist/iac-platform/compare/v1.26.2...v1.26.3) (2026-10-21)


### Bug Fixes

* **semaphore:** give apps-media a 2400-second rail ([#327](https://github.com/dryvist/iac-platform/issues/327)) ([200d2ef](https://github.com/dryvist/iac-platform/commit/200d2ef25bb0694a40e88b24ac65c0a321612930))

## [1.26.2](https://github.com/dryvist/iac-platform/compare/v1.26.1...v1.26.2) (2026-10-21)


### Bug Fixes

* **semaphore:** give apps-dns-pipeline a 2400-second rail ([#324](https://github.com/dryvist/iac-platform/issues/324)) ([303f7da](https://github.com/dryvist/iac-platform/commit/303f7daeebdae5258a734f1c2caaced13f3877c7))

## [1.26.1](https://github.com/dryvist/iac-platform/compare/v1.26.0...v1.26.1) (2026-10-21)


### Bug Fixes

* **semaphore:** give apps-collab a 3600-second rail ([#318](https://github.com/dryvist/iac-platform/issues/318)) ([44da32c](https://github.com/dryvist/iac-platform/commit/44da32ca308c93cbc657181df4ec8a9dd5d46302))

## [1.26.0](https://github.com/dryvist/iac-platform/compare/v1.25.2...v1.26.0) (2026-10-20)


### Features

* **semaphore:** raise the task rail for baseline-lxc, node-exporter and core-apps ([#302](https://github.com/dryvist/iac-platform/issues/302)) ([fb5e6cb](https://github.com/dryvist/iac-platform/commit/fb5e6cb1db8ac9ce944fd53f826abe2003beacff))

## [1.25.2](https://github.com/dryvist/iac-platform/compare/v1.25.1...v1.25.2) (2026-10-20)


### Bug Fixes

* **semaphore:** pass every survey value as an extra var ([#284](https://github.com/dryvist/iac-platform/issues/284)) ([5cf1b63](https://github.com/dryvist/iac-platform/commit/5cf1b63be52eed79ae92620341708a9186265a84))

## [1.25.1](https://github.com/dryvist/iac-platform/compare/v1.25.0...v1.25.1) (2026-10-20)


### Bug Fixes

* **deps:** pin the ansible-splunk Semaphore repository to v0.99.9 ([#282](https://github.com/dryvist/iac-platform/issues/282)) ([2e95131](https://github.com/dryvist/iac-platform/commit/2e95131533f21b8425cf15595e15dc1b9b89c25c))

## [1.25.0](https://github.com/dryvist/iac-platform/compare/v1.24.5...v1.25.0) (2026-10-20)


### Features

* **semaphore:** expose node-wide startall and stopall on the guest-power template ([#280](https://github.com/dryvist/iac-platform/issues/280)) ([a99f493](https://github.com/dryvist/iac-platform/commit/a99f493b4ffb94f7efd3deaeaf2f6886941a723d))

## [1.24.5](https://github.com/dryvist/iac-platform/compare/v1.24.4...v1.24.5) (2026-10-20)


### Bug Fixes

* **deploy:** refuse pins and real-domain values in compose/.env ([#267](https://github.com/dryvist/iac-platform/issues/267)) ([f0c335d](https://github.com/dryvist/iac-platform/commit/f0c335ddb93af8cd331584412a6bc6d5b20baa1b))

## [1.24.4](https://github.com/dryvist/iac-platform/compare/v1.24.3...v1.24.4) (2026-10-20)


### Bug Fixes

* **deploy:** take image pins from the tracked env example ([#265](https://github.com/dryvist/iac-platform/issues/265)) ([05bafa1](https://github.com/dryvist/iac-platform/commit/05bafa1de5cfbdb288769e40c2132630713940f0))

## [1.24.3](https://github.com/dryvist/iac-platform/compare/v1.24.2...v1.24.3) (2026-10-20)


### Bug Fixes

* **deploy:** sync every Semaphore project environment ([#260](https://github.com/dryvist/iac-platform/issues/260)) ([3622ac4](https://github.com/dryvist/iac-platform/commit/3622ac43451a36656f7d2abdfc80613bdb58adc3))

## [1.24.2](https://github.com/dryvist/iac-platform/compare/v1.24.1...v1.24.2) (2026-10-20)


### Bug Fixes

* scope AppRole env for bounds check ([#258](https://github.com/dryvist/iac-platform/issues/258)) ([0f3ecb7](https://github.com/dryvist/iac-platform/commit/0f3ecb7e4f5bc7dceb0ae0c25436091c6b8633e2))

## [1.24.1](https://github.com/dryvist/iac-platform/compare/v1.24.0...v1.24.1) (2026-10-19)


### Bug Fixes

* **semaphore:** restrict model store seed to develop ([#253](https://github.com/dryvist/iac-platform/issues/253)) ([8ad793a](https://github.com/dryvist/iac-platform/commit/8ad793aa5f192a03594aa8ca5b28b057e8c05f24))

## [1.24.0](https://github.com/dryvist/iac-platform/compare/v1.23.0...v1.24.0) (2026-10-19)


### Features

* **semaphore:** add AI model store seed template ([#251](https://github.com/dryvist/iac-platform/issues/251)) ([4fb1280](https://github.com/dryvist/iac-platform/commit/4fb1280fb42a6d56c21481af8a1de03276958cb1))

## [1.23.0](https://github.com/dryvist/iac-platform/compare/v1.22.0...v1.23.0) (2026-10-18)


### Features

* **terrakube:** add GitHub org secrets workspace ([#248](https://github.com/dryvist/iac-platform/issues/248)) ([cf3807b](https://github.com/dryvist/iac-platform/commit/cf3807bc06a5a3511ddd1c1ae581d8e25563afaa))

## [1.22.0](https://github.com/dryvist/iac-platform/compare/v1.21.0...v1.22.0) (2026-10-18)


### Features

* **semaphore:** schedule monthly node and guest upgrades ([7d00b9f](https://github.com/dryvist/iac-platform/commit/7d00b9fc1aa3fa4ae3cf44f92a4bf1b67142984f))
* **semaphore:** schedule monthly node and guest upgrades ([#245](https://github.com/dryvist/iac-platform/issues/245)) ([c5e9cd5](https://github.com/dryvist/iac-platform/commit/c5e9cd506605f9c63854f6e2d0ee5247462dc0a7))


### Bug Fixes

* **renovate:** track committed version pins ([4b28fce](https://github.com/dryvist/iac-platform/commit/4b28fcee1a5de1f705105da6121bcd989f0be74e))

## [1.21.0](https://github.com/dryvist/iac-platform/compare/v1.20.0...v1.21.0) (2026-10-18)


### Features

* add benchmark guest upgrade survey fields ([#243](https://github.com/dryvist/iac-platform/issues/243)) ([b3cfcd4](https://github.com/dryvist/iac-platform/commit/b3cfcd4be2fa45a275dd3d595b5a025f510bac5d))

## [1.20.0](https://github.com/dryvist/iac-platform/compare/v1.19.0...v1.20.0) (2026-10-17)


### Features

* **semaphore:** add benchmark templates ([#234](https://github.com/dryvist/iac-platform/issues/234)) ([772882e](https://github.com/dryvist/iac-platform/commit/772882e9f173ec90bff11cb7d33179e9b71e388f))

## [1.19.0](https://github.com/dryvist/iac-platform/compare/v1.18.0...v1.19.0) (2026-10-17)


### Features

* add Semaphore guest recovery template ([dbf4dba](https://github.com/dryvist/iac-platform/commit/dbf4dba9705d2b0a1a8d1b4450365b683960f88e))
* add Semaphore guest recovery template ([#228](https://github.com/dryvist/iac-platform/issues/228)) ([eb88e7f](https://github.com/dryvist/iac-platform/commit/eb88e7f19cee120afd63b01f6cfdd2276f1a78f2))

## [1.18.0](https://github.com/dryvist/iac-platform/compare/v1.17.0...v1.18.0) (2026-10-17)


### Features

* **terrakube:** declare locally executed workspaces from OpenBao ([#226](https://github.com/dryvist/iac-platform/issues/226)) ([6e3e3a3](https://github.com/dryvist/iac-platform/commit/6e3e3a3d489de6689a4195a80064e19366dc8a48))

## [1.17.0](https://github.com/dryvist/iac-platform/compare/v1.16.1...v1.17.0) (2026-10-17)


### Features

* **terrakube:** one tofu-github workspace per published organization ([#223](https://github.com/dryvist/iac-platform/issues/223)) ([75729f1](https://github.com/dryvist/iac-platform/commit/75729f1a72c804034943cc923b3e8aaf316db12d))

## [1.16.1](https://github.com/dryvist/iac-platform/compare/v1.16.0...v1.16.1) (2026-10-17)


### Bug Fixes

* **terrakube:** create the desired-state credential only for a configured repository ([#220](https://github.com/dryvist/iac-platform/issues/220)) ([5a30ead](https://github.com/dryvist/iac-platform/commit/5a30eadf3ffc85f568ab1ae4c9440138c8f31e4b))

## [1.16.0](https://github.com/dryvist/iac-platform/compare/v1.15.0...v1.16.0) (2026-10-17)


### Features

* **terrakube:** declare the tofu-github workspace inputs ([#218](https://github.com/dryvist/iac-platform/issues/218)) ([124662a](https://github.com/dryvist/iac-platform/commit/124662ad8a5342f1ed40c08ab291092295141e15))

## [1.15.0](https://github.com/dryvist/iac-platform/compare/v1.14.0...v1.15.0) (2026-10-17)


### Features

* **semaphore:** add GPU fan-control template ([#211](https://github.com/dryvist/iac-platform/issues/211)) ([d9f7619](https://github.com/dryvist/iac-platform/commit/d9f761992d4fabb5e56a882aa67055a17e1e8d05))
* **semaphore:** add scoped GPU fan-control template ([d9f7619](https://github.com/dryvist/iac-platform/commit/d9f761992d4fabb5e56a882aa67055a17e1e8d05))

## [1.14.0](https://github.com/dryvist/iac-platform/compare/v1.13.0...v1.14.0) (2026-10-17)


### Features

* add a fan-control preview template ([#209](https://github.com/dryvist/iac-platform/issues/209)) ([73a33f7](https://github.com/dryvist/iac-platform/commit/73a33f7bbc6d4f4854054c7e5171f60d3618a4a3))

## [1.13.0](https://github.com/dryvist/iac-platform/compare/v1.12.1...v1.13.0) (2026-10-16)


### Features

* **semaphore:** extend GPU profile task rail ([374d9a6](https://github.com/dryvist/iac-platform/commit/374d9a69953c23aa4be588b7c7ec7e777126dba2))
* **semaphore:** extend GPU profile task rail ([#207](https://github.com/dryvist/iac-platform/issues/207)) ([d5505ef](https://github.com/dryvist/iac-platform/commit/d5505efd73060a160b6a9b11576e0587dee4257c))

## [1.12.1](https://github.com/dryvist/iac-platform/compare/v1.12.0...v1.12.1) (2026-10-16)


### Bug Fixes

* **semaphore:** activate collection path before Galaxy install ([43eb6b8](https://github.com/dryvist/iac-platform/commit/43eb6b82a07549cfc5d7a63e89ec1791df5d1e42))
* **semaphore:** activate collection path before Galaxy install ([#205](https://github.com/dryvist/iac-platform/issues/205)) ([0bb8531](https://github.com/dryvist/iac-platform/commit/0bb8531745d6c7ab5c1c6b7d561c4702b9538f57))

## [1.12.0](https://github.com/dryvist/iac-platform/compare/v1.11.1...v1.12.0) (2026-10-16)


### Features

* **semaphore:** add GPU-scoped profile template ([#202](https://github.com/dryvist/iac-platform/issues/202)) ([a8cca1e](https://github.com/dryvist/iac-platform/commit/a8cca1e4b62cce149cbc4a05a2e3e8568d4a7bd1))

## [1.11.1](https://github.com/dryvist/iac-platform/compare/v1.11.0...v1.11.1) (2026-10-16)


### Bug Fixes

* **semaphore:** deploy ansible-secrets-management v0.20.1 ([#200](https://github.com/dryvist/iac-platform/issues/200)) ([7710d6c](https://github.com/dryvist/iac-platform/commit/7710d6c26a66f1f888fb4c6959e19b62f5435b1e))

## [1.11.0](https://github.com/dryvist/iac-platform/compare/v1.10.0...v1.11.0) (2026-10-14)


### Features

* **semaphore:** add the apps-postgres-roles template ([#198](https://github.com/dryvist/iac-platform/issues/198)) ([7629849](https://github.com/dryvist/iac-platform/commit/762984980f9af10a6f747f6efd130094e632a3d6))

## [1.10.0](https://github.com/dryvist/iac-platform/compare/v1.9.0...v1.10.0) (2026-10-14)


### Features

* **semaphore:** give the Hermes agent template a 2400-second task rail ([#196](https://github.com/dryvist/iac-platform/issues/196)) ([4add951](https://github.com/dryvist/iac-platform/commit/4add951027d41b645f7c37ce08afaf6d6ce384c6))

## [1.9.0](https://github.com/dryvist/iac-platform/compare/v1.8.0...v1.9.0) (2026-10-14)


### Features

* **semaphore:** add the apps-agent-sandbox template for the sandbox host converge ([#194](https://github.com/dryvist/iac-platform/issues/194)) ([c4baee1](https://github.com/dryvist/iac-platform/commit/c4baee17004b76c8eef2dd6d8ac6d882aa5e965f))

## [1.8.0](https://github.com/dryvist/iac-platform/compare/v1.7.0...v1.8.0) (2026-10-14)


### Features

* **semaphore:** set a 1800-second rail on the apps-core-apps template ([#192](https://github.com/dryvist/iac-platform/issues/192)) ([b8d7512](https://github.com/dryvist/iac-platform/commit/b8d75124399ba17a53e5a645e4c0c30a7b866b9f))

## [1.7.0](https://github.com/dryvist/iac-platform/compare/v1.6.0...v1.7.0) (2026-10-14)


### Features

* **semaphore:** add the apps-cribl-packs template for the Cribl pack install ([#190](https://github.com/dryvist/iac-platform/issues/190)) ([c5c2786](https://github.com/dryvist/iac-platform/commit/c5c2786b2f3d517d0a0a882bff9d9236444aab3d))

## [1.6.0](https://github.com/dryvist/iac-platform/compare/v1.5.0...v1.6.0) (2026-10-14)


### Features

* **semaphore:** give the apps-grafana template a 2400-second task rail ([#186](https://github.com/dryvist/iac-platform/issues/186)) ([9ed4ca5](https://github.com/dryvist/iac-platform/commit/9ed4ca578bc88f2ed9151869fcbbd89605bba4c0))

## [1.5.0](https://github.com/dryvist/iac-platform/compare/v1.4.0...v1.5.0) (2026-10-14)


### Features

* **semaphore:** give the ai-llm-serving template a 2400-second task rail ([#187](https://github.com/dryvist/iac-platform/issues/187)) ([3ab9c24](https://github.com/dryvist/iac-platform/commit/3ab9c248dc29b1497ac6c145969a23e6a36036c3))

## [1.4.0](https://github.com/dryvist/iac-platform/compare/v1.3.1...v1.4.0) (2026-10-14)


### Features

* **semaphore:** give the apps-cribl template a 2400-second task rail ([#184](https://github.com/dryvist/iac-platform/issues/184)) ([f578e3a](https://github.com/dryvist/iac-platform/commit/f578e3a2b17802da4034d2df402864449948dce8))

## [1.3.1](https://github.com/dryvist/iac-platform/compare/v1.3.0...v1.3.1) (2026-10-13)


### Bug Fixes

* **semaphore:** declare the pack sync as a controller-only template ([2c941d8](https://github.com/dryvist/iac-platform/commit/2c941d846b99ce674fa4619f98cb69986cb2a618))
* **semaphore:** declare the pack sync as a controller-only template ([#177](https://github.com/dryvist/iac-platform/issues/177)) ([2c941d8](https://github.com/dryvist/iac-platform/commit/2c941d846b99ce674fa4619f98cb69986cb2a618))

## [1.3.0](https://github.com/dryvist/iac-platform/compare/v1.2.0...v1.3.0) (2026-10-13)


### Features

* **semaphore:** add the apps-sync-cribl-packs template ([82ff0fd](https://github.com/dryvist/iac-platform/commit/82ff0fd1b6db5544ac61b2a55a54cd75da6c1111))
* **semaphore:** add the apps-sync-cribl-packs template ([#175](https://github.com/dryvist/iac-platform/issues/175)) ([82ff0fd](https://github.com/dryvist/iac-platform/commit/82ff0fd1b6db5544ac61b2a55a54cd75da6c1111))

## [1.2.0](https://github.com/dryvist/iac-platform/compare/v1.1.0...v1.2.0) (2026-10-13)


### Features

* **semaphore:** add a postgres restore-drill template ([d7d2562](https://github.com/dryvist/iac-platform/commit/d7d25629fef71596bf6a7edb391cf768d90c836c))
* **semaphore:** add a postgres restore-drill template ([#172](https://github.com/dryvist/iac-platform/issues/172)) ([0de6ca7](https://github.com/dryvist/iac-platform/commit/0de6ca7291a611633337fe94cb22d261e3cebeb1))

## [1.1.0](https://github.com/dryvist/iac-platform/compare/v1.0.2...v1.1.0) (2026-10-13)


### Features

* **semaphore-image:** install Nautobot client libraries ([2904929](https://github.com/dryvist/iac-platform/commit/29049290029efdfdde551e2ca166349171ade151))
* **semaphore:** add Nautobot collection templates ([d431575](https://github.com/dryvist/iac-platform/commit/d4315752f4623555c489f54ef8333377ff199640))
* **semaphore:** add the Nautobot collection templates ([#170](https://github.com/dryvist/iac-platform/issues/170)) ([5c4eec9](https://github.com/dryvist/iac-platform/commit/5c4eec93cba4a9b3334ae3bd5e82934140dc66da))
* **semaphore:** add unscheduled preflight templates ([ac71afa](https://github.com/dryvist/iac-platform/commit/ac71afa6b95bc7613d1aa4f3a70e2d82a252942b))


### Bug Fixes

* **semaphore:** use the current Nautobot drift playbook ([7235bfb](https://github.com/dryvist/iac-platform/commit/7235bfbb4adef7034c32a61b1d0d31077bd30ac7))

## [1.0.2](https://github.com/dryvist/iac-platform/compare/v1.0.1...v1.0.2) (2026-10-11)


### Bug Fixes

* **semaphore:** give apps-openbao-tagged the 3600-second rail ([#166](https://github.com/dryvist/iac-platform/issues/166)) ([f664584](https://github.com/dryvist/iac-platform/commit/f664584544086725f859cdaf28657a8df2c8ab46))

## [1.0.1](https://github.com/dryvist/iac-platform/compare/v1.0.0...v1.0.1) (2026-10-11)


### Bug Fixes

* **semaphore:** give proxmox-site the 3600-second rail ([#159](https://github.com/dryvist/iac-platform/issues/159)) ([f235190](https://github.com/dryvist/iac-platform/commit/f23519028912e799c312a75b12d15cd2e42d82b8))

## 1.0.0 (2026-10-11)


### Features

* add Semaphore LLM profile template ([b99ec72](https://github.com/dryvist/iac-platform/commit/b99ec726d26ec76f583d114a17bfd7b0f0cfdb39))
* **compose:** persist the executor provider cache and retry registry access ([#141](https://github.com/dryvist/iac-platform/issues/141)) ([50cf832](https://github.com/dryvist/iac-platform/commit/50cf832aff56355402c9477c3e580904a6c32e96))
* **deploy:** add --restart SERVICE to recreate one compose service ([#139](https://github.com/dryvist/iac-platform/issues/139)) ([f1f2cad](https://github.com/dryvist/iac-platform/commit/f1f2cad4f8bb3a71779294c43b88a4f7596bb2a0))
* **deploy:** publish only secret-zero to the Semaphore run environment ([#60](https://github.com/dryvist/iac-platform/issues/60)) ([af94a60](https://github.com/dryvist/iac-platform/commit/af94a60cb56dfac568658818ae3bebfb8ed1c62f))
* establish Terrakube fleet with OpenBao identity ([#15](https://github.com/dryvist/iac-platform/issues/15)) ([5cbc0d3](https://github.com/dryvist/iac-platform/commit/5cbc0d32d9694486719acb599fec5ec876642b92))
* **plane:** log the run environment in as the execution plane and fail a missed environment sync ([#58](https://github.com/dryvist/iac-platform/issues/58)) ([88745aa](https://github.com/dryvist/iac-platform/commit/88745aaead30abb53dbc16a02f1a0291d5757a49))
* **plane:** publish the reconcile identity's credential to the run environment ([#53](https://github.com/dryvist/iac-platform/issues/53)) ([63b1f57](https://github.com/dryvist/iac-platform/commit/63b1f5745ab6baec2cdfcf4c4fcf73a0858e2e7d))
* **semaphore:** 15-min task rail, shared parallelism budget, warm caches ([#120](https://github.com/dryvist/iac-platform/issues/120)) ([1528fb4](https://github.com/dryvist/iac-platform/commit/1528fb475381a02e3cc03449a21f545b6fbbf19e))
* **semaphore:** 900-second task rail with a develop-only promotion allowance ([#142](https://github.com/dryvist/iac-platform/issues/142)) ([2b5857b](https://github.com/dryvist/iac-platform/commit/2b5857bc9089d8afe68f23c648423f0da00512dc))
* **semaphore:** add a hermes-agent Ansible template ([#105](https://github.com/dryvist/iac-platform/issues/105)) ([fc4afd7](https://github.com/dryvist/iac-platform/commit/fc4afd726466c41a28803f837dc9460393a214cf))
* **semaphore:** add a manual openbao host secret-zero seed template ([#107](https://github.com/dryvist/iac-platform/issues/107)) ([d67260b](https://github.com/dryvist/iac-platform/commit/d67260b75523116780620f61c9d35db4f5f70ba6))
* **semaphore:** add a scoped runner-host template ([140163f](https://github.com/dryvist/iac-platform/commit/140163fd9b72d1175ca05e977b042f95ebe900ca))
* **semaphore:** add a Stream-only pipeline template ([24cb4d4](https://github.com/dryvist/iac-platform/commit/24cb4d4fcad3e41750b1311b1da9390c83615e6d))
* **semaphore:** add a vikunja-only apps template ([#103](https://github.com/dryvist/iac-platform/issues/103)) ([0b01c75](https://github.com/dryvist/iac-platform/commit/0b01c75fe08995cad709658f4fb197004637c45a))
* **semaphore:** add an ai-llm-router-rebuild template ([#117](https://github.com/dryvist/iac-platform/issues/117)) ([4e8c20e](https://github.com/dryvist/iac-platform/commit/4e8c20eedaa5c552f6c2bf2a67946b5b253603eb))
* **semaphore:** add an apps-status template ([#119](https://github.com/dryvist/iac-platform/issues/119)) ([5ccb868](https://github.com/dryvist/iac-platform/commit/5ccb8682e01ce97547488cbe111bd5ac7edc393f))
* **semaphore:** add ansible-proxmox-ai, hvac venv integration, and deploy sync ([#39](https://github.com/dryvist/iac-platform/issues/39)) ([6b5c06b](https://github.com/dryvist/iac-platform/commit/6b5c06b6ed23a83843734a75134589cd3fcba28c))
* **semaphore:** add apps-authelia scoped template ([#78](https://github.com/dryvist/iac-platform/issues/78)) ([5a21bc2](https://github.com/dryvist/iac-platform/commit/5a21bc2875e0e29353cd725a3b0501382c60df85))
* **semaphore:** add apps-baseline-docker-vms scoped template ([e1a245b](https://github.com/dryvist/iac-platform/commit/e1a245b3e1e2eed31f204b2e93e05967dc1f2083))
* **semaphore:** add apps-baseline-docker-vms scoped template ([75772c9](https://github.com/dryvist/iac-platform/commit/75772c9fa5ff14c139dab0ee9c3f513eff292b45))
* **semaphore:** add apps-grafana scoped template ([eb8ff60](https://github.com/dryvist/iac-platform/commit/eb8ff6054cfaefaa49601b32887fa48c465387ab))
* **semaphore:** add apps-node-exporter template ([#115](https://github.com/dryvist/iac-platform/issues/115)) ([2ff9518](https://github.com/dryvist/iac-platform/commit/2ff951849cf8f592d01492173ec0f7aec25055b3))
* **semaphore:** add apps-openbao-rotators catalog template ([#138](https://github.com/dryvist/iac-platform/issues/138)) ([a5a4709](https://github.com/dryvist/iac-platform/commit/a5a470904e886cda934e5a22dfa4e6b708e6923b))
* **semaphore:** add apps-prometheus scoped template ([9e70709](https://github.com/dryvist/iac-platform/commit/9e707096f3249f539450812d8c2058a96593b439))
* **semaphore:** add apps-prometheus scoped template ([9e2b3e1](https://github.com/dryvist/iac-platform/commit/9e2b3e17484bbf85529510a256d4a30b0b416f24))
* **semaphore:** add apps-site @ develop template ([#121](https://github.com/dryvist/iac-platform/issues/121)) ([ef0e20f](https://github.com/dryvist/iac-platform/commit/ef0e20f672db5cb102d9babca95597e94241c9eb))
* **semaphore:** add apps-traefik template for the ingress play ([#114](https://github.com/dryvist/iac-platform/issues/114)) ([dd0cbd4](https://github.com/dryvist/iac-platform/commit/dd0cbd45dafa944b2e73254de61d8fd48ec42976))
* **semaphore:** add apps-wall template for the wall play ([#112](https://github.com/dryvist/iac-platform/issues/112)) ([7ec7223](https://github.com/dryvist/iac-platform/commit/7ec7223caf58115bf5aeb150572ee7207d08e79d))
* **semaphore:** add Authelia SSO and wire Semaphore as the Ansible run platform ([47fb7da](https://github.com/dryvist/iac-platform/commit/47fb7dacdc6cb5871572922338bacf31b1742542))
* **semaphore:** add guest power and restart templates ([#140](https://github.com/dryvist/iac-platform/issues/140)) ([299624d](https://github.com/dryvist/iac-platform/commit/299624d20bdbe5b94f3faa75d8831bca2d44a64f))
* **semaphore:** add opentelemetry python packages to the ansible venv ([#110](https://github.com/dryvist/iac-platform/issues/110)) ([9958cee](https://github.com/dryvist/iac-platform/commit/9958ceec4f3b88e13e52eae3c370578796f9ed8d))
* **semaphore:** add proxmox-docker-lxc-features template ([#116](https://github.com/dryvist/iac-platform/issues/116)) ([a7c319a](https://github.com/dryvist/iac-platform/commit/a7c319a1518db93ca01f561454c2c69a98702680))
* **semaphore:** add proxmox-idrac-kiosk template ([#113](https://github.com/dryvist/iac-platform/issues/113)) ([63fee86](https://github.com/dryvist/iac-platform/commit/63fee860542b6f69b5826afc25285daffa0d0699))
* **semaphore:** add proxmox-node-exporter template ([#118](https://github.com/dryvist/iac-platform/issues/118)) ([e38d515](https://github.com/dryvist/iac-platform/commit/e38d515acaf7fd1967abccd6792025ee8173c53d))
* **semaphore:** add sandbox refresh schedule ([a95e179](https://github.com/dryvist/iac-platform/commit/a95e179b3c05991e877b686bc4aef8f2e14f2a71))
* **semaphore:** allow a longer task rail for the agent converge template ([dd60c1f](https://github.com/dryvist/iac-platform/commit/dd60c1f23f85046a8b4adb015b9b345b987e6e4e))
* **semaphore:** boot the execution plane on its own identity ([3a0e735](https://github.com/dryvist/iac-platform/commit/3a0e7355ee68558f328c66736645d192e9c1bfce))
* **semaphore:** converge the serving role and router from the profile dropdown ([#133](https://github.com/dryvist/iac-platform/issues/133)) ([7bef2a9](https://github.com/dryvist/iac-platform/commit/7bef2a914fe4e3e7d6ea2134f7de6c1385f6ca83))
* **semaphore:** declare a router-scoped converge template ([d86a2b3](https://github.com/dryvist/iac-platform/commit/d86a2b3e1db492f87b4e7ccfee959fe518239970))
* **semaphore:** declare a router-scoped converge template ([3e28f97](https://github.com/dryvist/iac-platform/commit/3e28f974c8f80c0ea561bc264c636f7a8d700e5a))
* **semaphore:** declare a scoped apps-cribl template ([#70](https://github.com/dryvist/iac-platform/issues/70)) ([d0e86bc](https://github.com/dryvist/iac-platform/commit/d0e86bc904959908ab0ff9eac486eba7368f9165))
* **semaphore:** declare scoped apps-zammad and apps-openbao-tagged templates ([#64](https://github.com/dryvist/iac-platform/issues/64)) ([537be9e](https://github.com/dryvist/iac-platform/commit/537be9eaab52318b74a479e97fd1ce36342b1ec4))
* **semaphore:** declare the project object graph in OpenTofu ([#37](https://github.com/dryvist/iac-platform/issues/37)) ([a4f4773](https://github.com/dryvist/iac-platform/commit/a4f47736b53b77c9728c7d6836453f7e10c10a75))
* **semaphore:** declare the scheduled AppRole rotation template ([#95](https://github.com/dryvist/iac-platform/issues/95)) ([a778b0d](https://github.com/dryvist/iac-platform/commit/a778b0d457a68259e21a292112eb8b3f815bcfdf))
* **semaphore:** deploy a release tag of each Ansible repository ([#145](https://github.com/dryvist/iac-platform/issues/145)) ([bc1dfef](https://github.com/dryvist/iac-platform/commit/bc1dfef4c99b6a8d76cb8a2c5a78e157d6a74aca))
* **semaphore:** enforce task duration via a native remote runner ([#99](https://github.com/dryvist/iac-platform/issues/99)) ([268af03](https://github.com/dryvist/iac-platform/commit/268af03db302d9fabdad641bf1d1973a7b25670e))
* **semaphore:** give ai-hermes-agent an 1800-second task rail ([6312660](https://github.com/dryvist/iac-platform/commit/6312660e86979cdb6fbd9b7de28aa5357b83ebd9))
* **semaphore:** give the execution plane its own identity, stop parking secrets ([94930da](https://github.com/dryvist/iac-platform/commit/94930da81ae8ba866691d674e7838641413d5ebe))
* **semaphore:** install nix in the runner image ([#94](https://github.com/dryvist/iac-platform/issues/94)) ([125c10d](https://github.com/dryvist/iac-platform/commit/125c10db1053a2619ea7c07a6f5d2ae610b44fb2))
* **semaphore:** load the run environment from OpenBao before every playbook ([#42](https://github.com/dryvist/iac-platform/issues/42)) ([0a4a807](https://github.com/dryvist/iac-platform/commit/0a4a807889e3dc904f42ca0486768945320783cd))
* **semaphore:** make the git ref of every run visible before it starts ([1318463](https://github.com/dryvist/iac-platform/commit/1318463f009588ff0be17805153e141505ffe4c3))
* **semaphore:** make the git ref of every run visible before it starts ([#49](https://github.com/dryvist/iac-platform/issues/49)) ([7339a44](https://github.com/dryvist/iac-platform/commit/7339a44001821d14e6eed686b68c0a134e06c43d))
* **semaphore:** mint git credentials from OpenBao for repository checkouts ([#44](https://github.com/dryvist/iac-platform/issues/44)) ([1a56d7a](https://github.com/dryvist/iac-platform/commit/1a56d7ab7521b41e35ab7d5ca3076c6933511005))
* **semaphore:** offer the GPQA and LiveCodeBench benchmark configs ([#132](https://github.com/dryvist/iac-platform/issues/132)) ([85d8900](https://github.com/dryvist/iac-platform/commit/85d8900b3007c20b37a6cf22c21fc1c54fb05559))
* **semaphore:** parameterize benchmark target inputs ([2f90c24](https://github.com/dryvist/iac-platform/commit/2f90c248d8876fbea6fdf0f55049a3f3df2665b4))
* **semaphore:** per-template opt-out of --diff, off for ai-hermes-agent ([8364915](https://github.com/dryvist/iac-platform/commit/8364915889be0d0544a46e442ce77c2c6cf73c94))
* **semaphore:** per-template opt-out of --diff, off for ai-hermes-agent ([3003d79](https://github.com/dryvist/iac-platform/commit/3003d79579783b2f1f61bad543d0051850aa6f11))
* **semaphore:** schedule sandbox refresh ([5bcdcb3](https://github.com/dryvist/iac-platform/commit/5bcdcb3a8025b976eaa78a1c673c67d72fcb0a6e))
* **semaphore:** ship the OpenBao CLI in the execution-plane image ([#43](https://github.com/dryvist/iac-platform/issues/43)) ([4b1c5d7](https://github.com/dryvist/iac-platform/commit/4b1c5d73b38ddb7631c24925bbf4b2ba86ffb81c))
* **semaphore:** split apps-site into scoped play-group templates ([#106](https://github.com/dryvist/iac-platform/issues/106)) ([df9a564](https://github.com/dryvist/iac-platform/commit/df9a56446a22cb058c480007a7a07ddd9b3b754b))
* **semaphore:** split the single project into one per repository ([#90](https://github.com/dryvist/iac-platform/issues/90)) ([cad2ef2](https://github.com/dryvist/iac-platform/commit/cad2ef264161f9300aaa80be21c7b4f0db0c5ba5))
* **sso:** single sign-on for the run UI and a second platform login path ([271e9cb](https://github.com/dryvist/iac-platform/commit/271e9cb1964fa8f0065f6ea990cf1d188f162c71))
* Terrakube + Semaphore central IaC tier (zero-keychain, native flows) ([49ea541](https://github.com/dryvist/iac-platform/commit/49ea5418da0ad368967c2dad3a527c37f34dbe9f))
* **terrakube:** add a targeted plan and apply template ([#134](https://github.com/dryvist/iac-platform/issues/134)) ([732860f](https://github.com/dryvist/iac-platform/commit/732860f2eb818ac0b1ddfd9ecf8e7201218d295b))
* **terrakube:** add OpenBao OIDC provider provisioning script ([#20](https://github.com/dryvist/iac-platform/issues/20)) ([e6298aa](https://github.com/dryvist/iac-platform/commit/e6298aa9538d5d052c5e8d49a582d361ba685c17))
* **terrakube:** declare job templates as code with an approval gate ([#86](https://github.com/dryvist/iac-platform/issues/86)) ([6e6ac37](https://github.com/dryvist/iac-platform/commit/6e6ac37b039e580b110d18ceb47b55e362a03611))
* **terrakube:** declare the semaphore workspace root input ([#72](https://github.com/dryvist/iac-platform/issues/72)) ([a2cdaed](https://github.com/dryvist/iac-platform/commit/a2cdaed13179c8b05d8ed014e1d228c4fdbd14ac))
* **terrakube:** federated OIDC credential scoped to one workspace ([#108](https://github.com/dryvist/iac-platform/issues/108)) ([ce91af6](https://github.com/dryvist/iac-platform/commit/ce91af6082e6f72a8f5867f866b695a9330bb94b))


### Bug Fixes

* **compose:** correct semaphore pin to v2.18.18, refresh env doc ([#5](https://github.com/dryvist/iac-platform/issues/5)) ([a03ef86](https://github.com/dryvist/iac-platform/commit/a03ef868a80086eb616964e13cafbc8c5d5649d8))
* **compose:** set executor CustomTerraformReleasesUrl to unblock runs ([#10](https://github.com/dryvist/iac-platform/issues/10)) ([48e0e30](https://github.com/dryvist/iac-platform/commit/48e0e3066bca840a28eaa2f2a5cad9ad074d48f8))
* **compose:** tag journald logs with the service name ([#87](https://github.com/dryvist/iac-platform/issues/87)) ([c580bd3](https://github.com/dryvist/iac-platform/commit/c580bd3df1d21f465a914b12d1942dce3d07c3c5))
* correct RustFS TK_OUTPUT credentials in platform sops env ([#3](https://github.com/dryvist/iac-platform/issues/3)) ([d51e5c5](https://github.com/dryvist/iac-platform/commit/d51e5c574ea78c3bbc385a9e340128adbd5d4f51))
* **deploy:** make Terrakube first boot actually work ([#6](https://github.com/dryvist/iac-platform/issues/6)) ([69d3e74](https://github.com/dryvist/iac-platform/commit/69d3e74deece49b484baeab2f7098716976ecbae))
* **deploy:** read only the stack's own OpenBao paths ([#62](https://github.com/dryvist/iac-platform/issues/62)) ([fa3743e](https://github.com/dryvist/iac-platform/commit/fa3743ef2e3b2be303c6e44ce0d30166098f409c))
* **deploy:** read the run-environment values from the central store ([#46](https://github.com/dryvist/iac-platform/issues/46)) ([f6df779](https://github.com/dryvist/iac-platform/commit/f6df779281004ac04f1a378c7ee8a373be4fd82f))
* **deploy:** resolve config from the source each value actually has ([be57aa5](https://github.com/dryvist/iac-platform/commit/be57aa5f6a0d61431357d5e4ff04a60c253e3c2b))
* **deploy:** resolve config from the source each value has ([7428948](https://github.com/dryvist/iac-platform/commit/7428948d0f89edc741a2e32f80c07686c3251b55))
* **deploy:** stop redeploying forever after a successful deploy ([20003d8](https://github.com/dryvist/iac-platform/commit/20003d87574cb525eeb8ddbb483fa773ec3c62e3))
* **dex:** admit the org-qualified group on the second connector ([f857775](https://github.com/dryvist/iac-platform/commit/f857775c77867a842d48740dd9bb73de289fb726))
* **dex:** restore the GitHub connector and derive the admin group from it ([#30](https://github.com/dryvist/iac-platform/issues/30)) ([e5497b1](https://github.com/dryvist/iac-platform/commit/e5497b15e6fc624522da9edcf19422837e409444))
* **exec-env:** 45 s budget and two retries on the login and KV read ([#65](https://github.com/dryvist/iac-platform/issues/65)) ([f521bf3](https://github.com/dryvist/iac-platform/commit/f521bf36c6f2ac094fab0304fa5ca95760f49a73))
* land dex gomplate + UI env-config.js fixes stranded after PR [#6](https://github.com/dryvist/iac-platform/issues/6) ([#7](https://github.com/dryvist/iac-platform/issues/7)) ([515fda8](https://github.com/dryvist/iac-platform/commit/515fda8b64f0c9788eee675b62e143bef89effd8))
* **renovate:** inherit org default preset (was a 404 preset) ([#11](https://github.com/dryvist/iac-platform/issues/11)) ([3eadc15](https://github.com/dryvist/iac-platform/commit/3eadc1543c60058d911798fad0b12a78934e3506))
* **renovate:** point env-pin managers at compose/.env.example ([#85](https://github.com/dryvist/iac-platform/issues/85)) ([5d23caf](https://github.com/dryvist/iac-platform/commit/5d23caf527f7494dcd4e6cc76ee27d62ba3bc092))
* **scripts:** set executable bit on provision-signing-key.sh ([#23](https://github.com/dryvist/iac-platform/issues/23)) ([9203c25](https://github.com/dryvist/iac-platform/commit/9203c25ea2b1f72a914ceeac219ce2e233d36bb6))
* **semaphore:** add the address-filter library the identity play needs ([#51](https://github.com/dryvist/iac-platform/issues/51)) ([85bcf69](https://github.com/dryvist/iac-platform/commit/85bcf69613f2d70330789ca4e57a20ef26608a74))
* **semaphore:** adopt the existing ai-llm-router template into state ([37c028c](https://github.com/dryvist/iac-platform/commit/37c028cbcd00f93fc64c7ddd261a25c081e39727))
* **semaphore:** adopt the existing ai-llm-router template into state ([5c35471](https://github.com/dryvist/iac-platform/commit/5c354719140e588677ce397a7ecbe204d89bfadb))
* **semaphore:** configure failure notification channel ([#125](https://github.com/dryvist/iac-platform/issues/125)) ([7d60014](https://github.com/dryvist/iac-platform/commit/7d600146ddfb806340a00a835559c2fbbb0aafd3))
* **semaphore:** derive every endpoint from one address ([#71](https://github.com/dryvist/iac-platform/issues/71)) ([50129b4](https://github.com/dryvist/iac-platform/commit/50129b41f73ce8cae46137706f7b053611c1a24f))
* **semaphore:** enforce the task duration budget the local job pool ignores ([#98](https://github.com/dryvist/iac-platform/issues/98)) ([de37a59](https://github.com/dryvist/iac-platform/commit/de37a59484f64110c0f5af7e50ad44c8069c2aa1))
* **semaphore:** enter the AI scoped templates through site.yml so the inventory loads ([777c959](https://github.com/dryvist/iac-platform/commit/777c959b2c6a27642ff7edf05e2481987acc43e6))
* **semaphore:** enter the AI scoped templates through site.yml so the inventory loads ([0d4c921](https://github.com/dryvist/iac-platform/commit/0d4c921e62c3b669f0484766a028ed784a77ca1f))
* **semaphore:** forward the OpenBao environment to repository checkouts ([#45](https://github.com/dryvist/iac-platform/issues/45)) ([aef06db](https://github.com/dryvist/iac-platform/commit/aef06db70b816e79e0982e410d0b2289dc4855b0))
* **semaphore:** give apps-openbao-rotators the 2400-second rail ([#154](https://github.com/dryvist/iac-platform/issues/154)) ([29c2ef9](https://github.com/dryvist/iac-platform/commit/29c2ef9d8c3b0e0b02fb8fff38be4b236d317a07))
* **semaphore:** give the router and openbao templates a 2400-second rail ([#146](https://github.com/dryvist/iac-platform/issues/146)) ([dc0c751](https://github.com/dryvist/iac-platform/commit/dc0c7511dbb6db4a0660395439fc7f2e5fb0933a))
* **semaphore:** install collections into a per-run directory ([#135](https://github.com/dryvist/iac-platform/issues/135)) ([7ebaccf](https://github.com/dryvist/iac-platform/commit/7ebaccfd3016e6e754fb5a3cda5b58ce67fae92e))
* **semaphore:** install pinned uv in runner image ([#136](https://github.com/dryvist/iac-platform/issues/136)) ([013ae75](https://github.com/dryvist/iac-platform/commit/013ae75c4da1c5bfe09fb949f31803008b2a6848))
* **semaphore:** install the two tools the runner image was missing ([#47](https://github.com/dryvist/iac-platform/issues/47)) ([7f23b75](https://github.com/dryvist/iac-platform/commit/7f23b75f81bf7734ff6d9ba197df332338406934))
* **semaphore:** lift the project-level task cap so unrelated templates run concurrently ([9c0075d](https://github.com/dryvist/iac-platform/commit/9c0075d944b949cfe3d08e3e7a7e47cdea449153))
* **semaphore:** lift the project-level task cap so unrelated templates run concurrently ([c42514c](https://github.com/dryvist/iac-platform/commit/c42514c8d91783bc0eff506ba24f95242632498c))
* **semaphore:** one version source for the Semaphore image pin ([#88](https://github.com/dryvist/iac-platform/issues/88)) ([1d1a387](https://github.com/dryvist/iac-platform/commit/1d1a387de1d7b1c1a9b9572dd665139e79314ebf))
* **semaphore:** precise PLAY RECAP semantics in the run-ansible wrapper ([b3d07a5](https://github.com/dryvist/iac-platform/commit/b3d07a50525b715ca68dc795b7d9d528901eb05b))
* **semaphore:** pull the upstream base image on build ([e9e3733](https://github.com/dryvist/iac-platform/commit/e9e3733935302f605031d5680a04efda459d19a5))
* **semaphore:** pull the upstream base image on build ([06bdc15](https://github.com/dryvist/iac-platform/commit/06bdc1509519f9246b87228bcefced150d31043d))
* **semaphore:** raise the server memory limit to 2048m ([b6d8066](https://github.com/dryvist/iac-platform/commit/b6d8066a9961b44f9c2b3dfa86bac63f3ba36d1b))
* **semaphore:** raise the server memory limit to 2048m ([f298f55](https://github.com/dryvist/iac-platform/commit/f298f558c271ad08bf398a24a50ed351137312fb))
* **semaphore:** read the runner registration token under its stored key name ([#100](https://github.com/dryvist/iac-platform/issues/100)) ([f757bba](https://github.com/dryvist/iac-platform/commit/f757bbad63e5fe0edcd8fcef66128e93ec830318))
* **semaphore:** register the runner enabled and named ([#102](https://github.com/dryvist/iac-platform/issues/102)) ([9eb5942](https://github.com/dryvist/iac-platform/commit/9eb5942d4fb8ec9ec0f532472b94d72c5c2ac7ac))
* **semaphore:** register the runner over the compose network ([#101](https://github.com/dryvist/iac-platform/issues/101)) ([9a6fe7d](https://github.com/dryvist/iac-platform/commit/9a6fe7d1f33bd3490aef75f7af897875be7a5b8a))
* **semaphore:** run the drift report through the run wrapper ([#61](https://github.com/dryvist/iac-platform/issues/61)) ([fea9400](https://github.com/dryvist/iac-platform/commit/fea9400bf7231c6c38f40968760b505107d6d69b))
* **semaphore:** run the openbao rotate and seed templates from ansible-secrets-management ([#149](https://github.com/dryvist/iac-platform/issues/149)) ([17d74b0](https://github.com/dryvist/iac-platform/commit/17d74b006eaa56354734c162c91610f5cc358ea6))
* **semaphore:** serialise tasks until the run container's memory budget allows two ([9aeb108](https://github.com/dryvist/iac-platform/commit/9aeb108a4bc22dba74412239b86062750ba05b0e))
* **semaphore:** serialise tasks until the run container's memory budget allows two ([54d204b](https://github.com/dryvist/iac-platform/commit/54d204bb41fd654ee94c20a57c92b949fd9e56d5))
* **semaphore:** set the global task-concurrency cap explicitly ([#89](https://github.com/dryvist/iac-platform/issues/89)) ([512b011](https://github.com/dryvist/iac-platform/commit/512b011a5d95b906ee5c240d2f8eddbb14803875))
* **semaphore:** size the container for the Ansible workers it forks ([#50](https://github.com/dryvist/iac-platform/issues/50)) ([d1dd1c3](https://github.com/dryvist/iac-platform/commit/d1dd1c30d397074810d820f794515e5aba68c04f))
* **semaphore:** split templates-catalog.tf under the 12 KB size gate ([d442384](https://github.com/dryvist/iac-platform/commit/d442384c94de84a1c8e064113a388f5b3df86c66))
* **semaphore:** stop every task at 20 minutes and build no preview variant of the full converge ([0157153](https://github.com/dryvist/iac-platform/commit/0157153aad5bf5147eba45c11b6266594bd3ff78))
* **semaphore:** stop every task at 20 minutes and build no preview variant of the full converge ([8b9e6d2](https://github.com/dryvist/iac-platform/commit/8b9e6d227e1616296f7431df06ee93d1e2b574aa))
* **semaphore:** sync discovered project environments ([#126](https://github.com/dryvist/iac-platform/issues/126)) ([fe573af](https://github.com/dryvist/iac-platform/commit/fe573af46b974e1f2eb05983480725302789903e))
* **semaphore:** sync Terrakube workspace selectors ([#131](https://github.com/dryvist/iac-platform/issues/131)) ([58f2939](https://github.com/dryvist/iac-platform/commit/58f2939ed42227024216c9362754e1d3a7c4147b))
* **semaphore:** use a comma-separated host limit on the scoped pipeline template ([54806cb](https://github.com/dryvist/iac-platform/commit/54806cb8cfb5c7be0d43f2703fc3cc8eb6c920ca))
* **semaphore:** validate stored API token ([53f354d](https://github.com/dryvist/iac-platform/commit/53f354d4a61b097e6f1d3eeb0b6a4d99c0aabc99))
* **semaphore:** validate stored API tokens ([48eb527](https://github.com/dryvist/iac-platform/commit/48eb52777b07c8051de039e0914578ec965e8f16))
* source platform secrets from OpenBao, retire SOPS ([#4](https://github.com/dryvist/iac-platform/issues/4)) ([8f4aeac](https://github.com/dryvist/iac-platform/commit/8f4aeacdcd7f6c77bf5ca96c13fea5e37dcaafbd))
* **terrakube:** align team resource with Terrakube API (drop approveJob force-replace) ([#18](https://github.com/dryvist/iac-platform/issues/18)) ([ba8e278](https://github.com/dryvist/iac-platform/commit/ba8e278015337a05c36fc44c50453a151de805dd))
* **terrakube:** bump to 2.33.2 ([b8c146f](https://github.com/dryvist/iac-platform/commit/b8c146f382690efb795b68111289145ccd307ae8))
* **terrakube:** bump to 2.33.2 — template jobs no longer stall on VCS-less workspaces ([592d51b](https://github.com/dryvist/iac-platform/commit/592d51b1da2da0eec0326c1ab799cac09c3e335d))
* **terrakube:** close dynamic-credentials workload-identity gap ([#19](https://github.com/dryvist/iac-platform/issues/19)) ([2963b95](https://github.com/dryvist/iac-platform/commit/2963b958317884a69d589775acbceda0759be1f1))
* **terrakube:** disable RDB save, cap Redis memory with LRU eviction ([#97](https://github.com/dryvist/iac-platform/issues/97)) ([760e97e](https://github.com/dryvist/iac-platform/commit/760e97edb2205d1bd967dff5b7de7026fabc4b0a))
* **terrakube:** import the existing admins team into state ([#92](https://github.com/dryvist/iac-platform/issues/92)) ([c6e4870](https://github.com/dryvist/iac-platform/commit/c6e48706d6ca33b8499475698cabadd1d55217ff))
* **terrakube:** import the existing openbao_auth_path workspace variables ([#93](https://github.com/dryvist/iac-platform/issues/93)) ([626cba7](https://github.com/dryvist/iac-platform/commit/626cba78c879d65341469737b382c1598e5bc822))
* **terrakube:** serve tofu releases from a pinned static file ([#26](https://github.com/dryvist/iac-platform/issues/26)) ([e578f84](https://github.com/dryvist/iac-platform/commit/e578f846d6b8ab6d2aafd5b77ea6f19036dc97d6))
* **terrakube:** trim the desired_state_apply template comment to one line ([#109](https://github.com/dryvist/iac-platform/issues/109)) ([561a90a](https://github.com/dryvist/iac-platform/commit/561a90a1aa7b27b14d1eca4738e4ec8e47a826e8))
* **vault:** set skip_child_token to true on vault provider ([#21](https://github.com/dryvist/iac-platform/issues/21)) ([cb249e8](https://github.com/dryvist/iac-platform/commit/cb249e8f00a40cfe837532452e63bc167279a407))
