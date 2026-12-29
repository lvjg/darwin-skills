# Darwin

> 帮助 Codex 审视方案、改进代码，并验证交付结果。

使用 Codex 完成工程任务时，你可能遇到过这些情况：方案不断补充，复杂度也不断增加；代码写出来了，关键问题却没有解决；测试全部通过，真实流程仍然走不通。

Darwin 是一组面向 Codex 的工程 Skills，把技术方案设计、视觉设计、专业评审和结果验证落实到具体任务中。你可以从一次方案评审开始，也可以在需要多方交接、独立评审验收或并行推进时使用 `supervisor` 协调推进。

[快速开始](#快速开始) · [选择 Skill](#skills) · [使用示例](#使用示例) · [安装与更新](#安装与更新)

## 为什么需要 Darwin

| 工作中遇到的问题 | Darwin 的处理思路 |
| --- | --- |
| 方案写清了模块职责，却没解释关键问题如何解决 | 建立整体理解，深入关键机制，按需研究成熟方法并作出设计取舍。 |
| 页面内容齐全，用户却很难找到重点 | 从受众和使用场景确定视觉方向，用实际内容安排阅读顺序，查看成品并调整。 |
| 方案和代码不断增加，必要性却说不清 | 从实际问题、消费者和约束判断哪些结构值得保留，寻找更简单可靠的实现。 |
| 测试通过，但还不能确认用户目标已经实现 | 沿真实使用路径检查可见结果、最终状态和必要副作用。 |
| 任务跨越多个回合后，目标、决定和进度逐渐失真 | 持续维护目标、有效决定、未完成事项和结果证据。 |

每个 Skill 承担一项明确的专业责任。按当前问题选择需要的能力；跨多项工作的长任务可以交给 `supervisor` 协调。评审和验证围绕实际方案、代码版本或运行环境展开，让结论能够追溯到依据。

## 快速开始

先尝试一次设计评审。使用 [Agent Skills CLI](https://github.com/vercel-labs/skills) 安装 `design-reviewer`，需要 Node.js 18 或更高版本：

```sh
npx skills add lvjg/darwin-skills --skill design-reviewer --global --agent codex --yes
```

在 Codex 中打开你的项目，将下面的路径替换为实际设计文档。评审会读取相关材料并给出判断，保持只读：

```text
$design-reviewer 评审 docs/design.md。
结合当前代码判断：方案是否解决了原问题，
关键假设是否成立，是否存在更简单且可靠的路线。
```

评审会说明方案能否支撑当前决定，区分必须解决的问题和可以后续改进的结构性成本。也可以限定一个问题，结论仅覆盖指定范围。

```text
$design-reviewer 只评审 docs/design.md 的职责划分。
下季度已确定要调整计费规则，请判断哪些地方需要重新解释规则，
哪些地方只需更新生成产物。保留柜台离线试算能力。
```

没有设计文档、但已有代码改动时，可以安装 `code-reviewer`，从下面的[代码审查示例](#使用示例)开始。

## Skills

从你当前要完成的任务选择 Skill，点击名称查看详细用法。

| 你现在需要 | Skill | 主要产出 |
| --- | --- | --- |
| 创建或完善系统、功能、流程、局部机制或 Agent/Harness 的技术方案 | [`$system-designer`](skills/design/system-designer/SKILL.md) | 范围相称、机制具体、有取舍依据的设计 |
| 为界面、文档、演示、图形或动效设计视觉表现 | [`$visual-designer`](skills/design/visual-designer/SKILL.md) | 视觉方案或按要求制作、改进的作品 |
| 只读评审未实施的技术方案 | [`$design-reviewer`](skills/design/design-reviewer/SKILL.md) | 设计评审结论与改进建议 |
| 只读审查具体代码交付 | [`$code-reviewer`](skills/development/code-reviewer/SKILL.md) | 有依据的发现与验收判断 |
| 保持已定行为和契约，直接改进现有代码的可维护性 | [`$code-simplifier`](skills/development/code-simplifier/SKILL.md) | 更易理解、修改和验证的实现及验证结果 |
| 推导或执行端到端验收 | [`$e2e-verifier`](skills/verification/e2e-verifier/SKILL.md) | 验收用例或执行证据 |
| 评价用户任务中的信息取舍、交互与视觉设计 | [`$ux-reviewer`](skills/verification/ux-reviewer/SKILL.md) | 有依据的体验判断与复查建议 |
| 诊断 AGENTS.md 和 Skill 指令，默认不修改 | [`$skill-doctor`](skills/maintenance/skill-doctor/SKILL.md) | 指令问题、保留项与修改建议 |
| 从目标规划交付，协调分工、独立评审或并行执行 | [`$supervisor`](skills/coordination/supervisor/SKILL.md) | 整体交付结果、验证依据和未决事项 |

`skill-doctor` 支持按任务描述自动选用，也支持显式调用；其他 Skill 需要显式调用。自动选用取决于运行环境的技能发现和匹配结果。

## 使用示例

安装相应 Skill 后，在 Codex 中描述任务并用 `$名称` 调用。以下示例可独立使用；请将路径、比较分支和业务场景替换为实际对象。

**改进页面的视觉设计**

```text
$visual-designer 重新设计并实现订单详情页。
客服接到电话时需要尽快找到最近一次退款的金额、进度和下一步操作。
保留现有功能和品牌风格，检查桌面和手机上的实际效果。
```

只需要方案时，可以指定“给出排版方案，先不改代码”。需要独立判断现有页面是否便于客服完成任务时，使用 `$ux-reviewer`。

**审查一次代码交付**

```text
$code-reviewer 审查当前分支相对 main 的订单取消实现。
以需求文档约定的取消和退款规则为准，
沿实际调用路径检查必要的状态更新、退款处理及失败恢复是否完整。
```

评审会对照改动前后的维护成本。已有问题只有在妨碍本次交付达成目标时才阻塞验收。专项审查只对指定范围下结论，偶然发现的重大范围外风险会单独报告。需要可选改进建议时，可以请评审者结合一项真实的维护任务评价整体代码质量。

```text
$code-reviewer 评审当前分支相对 main 的退款实现，判断能否提交。
也请评价整体代码质量。运营每周按套餐调整退款条款，
请看研发修改、复核和定位测试失败各要做哪些工作。
```

**改进一段已有实现**

```text
$code-simplifier 改进当前分支新增的配置加载逻辑。
保持现有命令行为，直接修改并验证。
```

指定改动范围和要保留的行为。三个独立的只读 Agent 并行[设计更简单的整体方案](skills/development/code-simplifier/references/solution-design.md)、[发现主方案之外的问题](skills/development/code-simplifier/references/independent-improvements.md)、[找出可能丢失的行为和测试保护](skills/development/code-simplifier/references/behavior-and-verification.md)。无法委派时由负责简化的执行者分别调查。

负责简化的执行者统一决策和实施。在保留既有行为和测试检出能力的前提下，优先消除不必要的工作。方案难以取舍时，用实际维护场景比较需要理解、修改和验证的内容。复用调查证据，落实有依据且值得做的独立改进，收益不足时保留原样。对照接手版本验证实际删改，原有缺陷另行报告，仅对仍不确定的重要行为差异做独立复核。

**先明确如何验收真实流程**

```text
$e2e-verifier 为“用户取消订单并收到退款”推导端到端验收用例。
覆盖正常流程和关键失败情况，说明每个用例需要观察什么结果。先不执行。
```

**从交付目标安排工作**

```text
$supervisor 按 docs/requirements.md 完成订单取消功能。
用户重复点击也只能退款一次，客服要能查到最终结果。
可以修改代码并在本地验证，不操作线上订单。交付前需要独立代码评审。
```

说明目标、可操作范围和必须满足的条件即可。若重复请求的处理方式尚未确定，Supervisor 会先安排核实退款接口如何处理重复请求。已有方案和证据仍适用时，可直接安排接入。交付时核对本地测试中的退款次数与客服看到的结果，说明哪些线上行为尚未验证。

## 工作原理

各 Skill 可以独立使用，按任务需要组合。技术设计负责形成方案，视觉设计负责作品呈现，评审负责独立判断，简化负责修改实现，验证负责取得结果证据。用户可以直接调用任意一项，无需走完固定流程。

单个执行者能完成的任务，即使跨多轮或需要等待，也可以直接处理。需要主会话专职协调时，显式调用 `$supervisor`。主会话从验收条件倒推关键决定、工作和证据，按依赖分工。只有用户明确指定时，主会话才在授权范围内直接承担相应工作。

Supervisor 在授权内自主推进。必要信息无法自行取得、需要有权方取舍或另行授权时，只暂停相关工作。审批要求以当前约定为准。例如，部分退款的规则尚待业务方决定时，团队仍可核对重复请求的处理方式。

Supervisor 按责任从当前可用的 Skill 中选择，优先使用宿主提供的描述，必要时查看可信安装目录或源码仓库中的 Skill 声明。一个 Worker 可以组合使用多项能力，通用工作可直接交普通 Worker。选用 Skill 不扩大操作权限。用户指定的 Skill 或必要能力不可用时，说明缺口。

交接时说明任务依据、权限、何时需要及时反馈以及交付时要返回的证据。无法选择性继承时，Worker 从空白上下文接收履责所需的信息。发现会改变其他工作安排的事实时，及时告知相关方，后续工作具备条件即可开始。

每个执行者都要验证自己的交付。要求独立的评审、验收或审计由未参与相应执行的 Worker 承担，避免作者自述预设结论。是否需要额外的独立检查取决于出错的后果、纠正成本和已有证据。

主会话依据契约和直接证据处理分歧。关键前提变化时，重新审视受影响的决定，保留仍然有效的成果。收尾时核对整体结果、临时资源和最终版本的验证依据。详见 [Supervisor 文档](skills/coordination/supervisor/SKILL.md)。

![Darwin 系统变更控制闭环](assets/system-delivery-loop.png)

*一条系统变更路径示例：围绕目标选择当前需要的设计、评审和验证工作，根据结果证据决定下一步。*

## 安装与更新

查看可安装的 Skills：

```sh
npx skills add lvjg/darwin-skills --list
```

全局安装全部 Skills，或重新运行同一命令更新、补齐：

```sh
npx skills add lvjg/darwin-skills --skill '*' --global --agent codex --yes
```

只安装一项时，将 `'*'` 替换为 Skill 名称；项目级安装去掉 `--global`。目录调整和历史名称迁移见 [迁移指南](MIGRATIONS.md)。

## 维护

Skill 源码统一放在 `skills/<category>/<skill-name>/`，分类不改变安装和调用名称：

| 目录 | 用途 |
| --- | --- |
| `skills/coordination/` | 任务协调 |
| `skills/design/` | 技术方案设计与评审、视觉设计 |
| `skills/development/` | 代码审查与实现简化 |
| `skills/verification/` | 功能验收与体验走查 |
| `skills/maintenance/` | 指令维护 |

在各自 `SKILL.md` 的 `name` 和 `description` 中声明名称、用途和适用边界。新增或调整专业能力时，同步更新对应的说明和评测，无需在 Supervisor 中登记。

`.agents/` 用于本地开发辅助技能，不属于发布目录。修改发布文件后，运行静态包校验：

```sh
ruby scripts/validate-skills.rb --base HEAD
```

每个 Skill 均有 eval 集。需要验证模型行为时，按 [Skill 评测指南](evals/README.md) 运行。真实任务中的缺陷与用例冲突时，应修正用例，避免为通过评测扭曲 Skill。

[Validation workflow](.github/workflows/validation.yml) 在 PR 和 `main` 上执行静态包校验、eval 格式检查和 [Code Simplifier 裁判取证回归](evals/README.md#code-simplifier-主动发现与纠正)，不调用模型。模型评测只支持对应环境和用例的结论，实际交付仍需取得相应结果证据。

## 全局工程指令模板

[`templates/AGENTS.md`](templates/AGENTS.md) 提供可复用的 Codex 全局工程原则。使用前请审阅，并与已有全局指令合并去重。模板不会由 Agent Skills CLI 安装，也不会在仓库根目录执行任务时作为项目指令自动加载。

## 许可证

本项目采用 [MIT License](LICENSE)。
