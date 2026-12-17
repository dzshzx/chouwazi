# 抽袜子：App Store 发布与审核

目标为全球上架，包含中国大陆。

## 当前状态与材料入口

- 个人 Apple 开发者会员。云端 macOS 的签名、上传和恢复流程见 [TESTFLIGHT.md](TESTFLIGHT.md)。
- 应用在设备内完成多指随机选择；没有账号、广告、内购、分析 SDK 或业务服务器。触点和结果只在运行时内存中处理。
- 支持与隐私页已发布到独立站点 [chouwazi.646598.xyz](https://chouwazi.646598.xyz/)，公开支持邮箱为 `dzshzxdev@163.com`，已实测收信；本 App 尚未办理 App 备案。

Apple 的[必填属性表](https://developer.apple.com/help/app-store-connect/reference/app-information/required-localizable-and-editable-properties)与[版本信息说明](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)是字段依据。隐私入口等代码变更后须重新构建并增加构建号。

## 独立支持站点与备案

三语页面位于 `https://chouwazi.646598.xyz/` 的 `zh-Hans/`、`zh-Hant/`、`en/` 子目录下，文件名为 `privacy.html` 和 `support.html`。站点部署在独立静态目录。网站页脚显示现有网站备案信息，其用途与 App 备案不同。

工信部通知要求在境内从事 App 互联网信息服务的主办者备案，已有网站备案主体可补充 App 信息；网站备案号不能直接当成本 App 已备案的证明。官方通知未直接给出本项目这种纯本地随机选择应用的个案判定。[工信部通知](https://www.gov.cn/zhengce/zhengceku/202308/content_6897341.htm)、[工信部解读](https://wap.miit.gov.cn/zwgk/zcjd/art/2023/art_39b4f1acc36745b98478e0ec3e07128d.html)

Apple 当前说明是“部分 App”需要 ICP 信息；腾讯备案渠道 FAQ 则明确把上应用商店的单机离线 App 纳入办理口径。应向 Apple 确认本 App 的中国大陆上架要求，再向原接入商或所在地管局核对真实填报方式。备案表的后台域名应反映真实接入；本 App 没有业务服务器，隐私政策网站仅提供网页。[Apple App 信息](https://developer.apple.com/cn/help/app-store-connect/reference/app-information/app-information/)、[腾讯 FAQ](https://cloud.tencent.cn/document/product/243/97691)、[阿里 FAQ](https://help.aliyun.com/zh/icp-filing/basic-icp-service/support/basics-about-icp-filling-for-apps)

本 App 的核心用途是多人同时触屏后随机选出一位。产品定位为离线随机选择工具，商店主类目采用 Utilities（工具）；按这一真实用途准备描述、截图及审核说明。[Apple 类目说明](https://developer.apple.com/app-store/categories/)

若需 App 备案，可先整理下列资料，不把不适用字段编造完整：

- 现有备案主体、证件、省份、接入商、域名及备案号，由维护者提供或确认；证件只交给实际办理平台。
- App 名称“抽袜子”、iOS Bundle ID `com.alex.chouwazi`、实际用途、分发平台及运营安排。
- iOS 特征信息按办理平台要求从当前分发证书取得，包括公钥与证书 SHA-1；这不是域名的 HTTPS 证书。证书更新时核对是否需变更备案。[阿里特征信息说明](https://help.aliyun.com/zh/icp-filing/basic-icp-service/user-guide/fill-in-app-feature-information)
- Android 当前只是调试签名试用包，不能把每次 CI 的临时签名当成持续分发的备案签名。

## 商店材料：必需与可选

| 材料 | 本项目准备方式 |
| --- | --- |
| 名称、描述、关键词 | 简体、繁体、英文；只描述真实随机选择、倒计时和离线功能 |
| 类别、年龄分级、内容权利 | Utilities（工具）；按随机选择功能完成问卷 |
| 隐私政策、隐私标签 | 公共网页和 App 内入口；核对应用与 SDK 不向设备外发送用户数据 |
| 支持 URL、版权、审核联系人 | 版权署名 `dzshzx`；审核联系人与公开邮箱用途分开 |
| iPhone/iPad 截图 | 当前应用真实运行画面，三语首页、抽选结果与隐私页 |
| 审核备注与演示 | 完整六项说明，以及从启动到抽选、再次抽选和隐私页的真机录屏 |
| 价格、发行地区与发布方式 | 在 175 个国家和地区免费上架，包含中国大陆 |
| App Preview、推广文字、Marketing URL、自定义 EULA | 可选，不是首次送审的必填项；暂不制作 |
| Product page Header / Search Results 创意素材 | 与截图独立，Apple 明确列为可选；暂不制作 |

Apple 要求所有 App 在商店资料和 App 内提供易于访问的隐私政策。仅在设备内处理、不发送到设备外的数据不属于其隐私标签定义的“收集”；是否申报 Data Not Collected 还须结合实际嵌入 SDK 和产物核对。[审核指南 5.1.1](https://developer.apple.com/app-store/review/guidelines/#privacy)、[隐私标签定义](https://developer.apple.com/app-store/app-privacy-details/)

### 支持与隐私网页

源文件在 `store/site/`，公开地址、邮箱与版权署名在 `store/site-config.json`。内容覆盖应用本地处理、平台诊断、主动联系支持和网站托管边界，不把网站访问日志混同为应用上传数据。

```sh
# 本地草稿：缺少公开信息时仍可预览，带显著草稿标记和 noindex。
bash scripts/tool.sh store-site --preview
# 完整信息确认后生成可部署文件；缺项会直接失败。
bash scripts/tool.sh store-site
```

输出为 `build/store-site/`，入口 `index.html`。发布 manifest 所列的九个公共文件，manifest 留在本地。页面无脚本、分析代码或登录要求；网站托管边界见网页隐私政策。草稿预览地址不能填写为正式商店 URL。

网页源码与生成产物由本应用仓库维护，发布到上述独立站点目录。正式生成前核对 HTTPS 地址、公开邮箱与实际托管政策；生成器会拒绝缺少公开信息的正式构建。

### 当前截图规格

截至核对日，官方页面顶部要求至少一张 **iPhone 灵动岛中尺寸**截图；本项目也支持 iPad，所以还要至少一张 **iPad 13 英寸**截图。每种尺寸允许 1–10 张，无透明度。

- iPhone：1179 × 2556 或 1206 × 2622；本项目准备 1206 × 2622。
- iPad：2064 × 2752 或 2048 × 2732；本项目准备 2064 × 2752。
- 截图与用户将安装的版本和语言一致，保留来源 SHA、设备、运行时、尺寸和画面状态记录。模拟器截图不等于真机触控、震动验收。

自动入口是 Actions 的 `Capture iOS App Store screenshots`。

上传时使用当前 App Asset Library，在版本本地化下分别建立 iPhone medium 与 iPad 13 的截图位置。Apple 已将旧截图集 API 标记为弃用；程序化上传应从 `appAssetLibraryRefData` 读取当前规格与位置组，核对图片处理完成和各语言的顺序，不硬编码旧屏幕枚举。[Apple 资产库迁移说明](https://developer.apple.com/documentation/appstoreconnectapi/migrating-to-the-app-asset-library)

旧文章中的“只准备 6.5/6.9 英寸”清单不能直接套用新页面。Header/Search Results 是可选素材；新 iPhone Duo 截图到 2027 年 4 月才成为必需项。提交当天仍须以后台实际提示和[截图规格](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)、[素材说明](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-your-app-store-assets)、[发布说明](https://developer.apple.com/help/app-store-connect/release-notes/)核对。
