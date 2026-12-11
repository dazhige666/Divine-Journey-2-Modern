# Dj2JeiIdFix

随整合包分发的小补丁模组：给 Modular Machinery CE 的三个 JEI 配方材料（生命源质、恶魔意志、源质要素）补上非空的资源 id，让 HEI 能为它们创建 `IngredientListElement`。

## 修的是什么

HEI 4.37 起，`IngredientListElement.create(...)` 会调用材料的 `IIngredientHelper.getResourceLocation(...)`。它的默认实现是：

```java
new ResourceLocation(getModId(ingredient), getResourceId(ingredient))
```

MMCE 2.3.2 的 `LifeEssenceHelper`、`DemonWillHelper`、`AspectHelper` 的 `getResourceId` 直接 `return null`，`ResourceLocation` 构造器里的 `Validate.notNull(path)` 随即抛 NPE。`IngredientListElement.create` 捕获这个异常、打印 `Found a broken ingredient`、返回 `null`。

正常情况下这个 null 会被 HEI 自己丢掉，但装了 JEI Utilities 0.2.15 时，它的浏览历史会把 null 原样存进列表；等历史面板出现（背包界面行数足够时），HEI 的 `IngredientListBatchRenderer` 拿 null 去渲染，打开背包就崩。

修好 `getResourceId` 之后 `create` 能成功，历史里不再有 null。它修的是根因，不是崩点。

## id 方案

| 材料 | getResourceId |
|---|---|
| 生命源质 | `lifeessence` |
| 恶魔意志 | `demon_will_<类型唯一 id，小写>`（取自 helper 自己的 `getUniqueId`） |
| 源质要素 | `aspect_<要素 tag>`（空列表回退 `aspect_unknown`） |

不引用任何 Minecraft 类型（id 通过目标类自己的 `getUniqueId` 拼），因此可以用普通 `javac --release 8` 编出 Java 8 字节码。

## 构建

```powershell
pwsh -File build.ps1
```

产物写到 `overrides/mods/Dj2JeiIdFix-1.0.0.jar`，直接随包分发。

可用参数：

- `-InstanceDir`：提供 MMCE / Thaumcraft / HEI jar 的实例目录，默认本机测试实例；
- `-JdkHome`：JDK 目录，默认自动找 `%USERPROFILE%\.cleanroom\java` 下的运行库；
- `-OutJar`：输出路径。

编译需要对 cleanroom jar（Java 25 字节码）可读的 javac，即 JDK 25 或更新；编译目标仍是 Java 8。

## 安装与配套

- jar 放 `overrides/mods/`，随 CurseForge 格式包分发；
- 配套配置：`overrides/config/jeiutilities/jeiutilities.cfg` 里 `history.enableHistory=true`（关掉历史就不需要本补丁，但书签记录具体配方的功能也会消失）；
- 只影响客户端。

## 限制

- 目标方法描述符写死（`.../DemonWill;)Ljava/lang/String;` 等），`defaultRequire: 1` 会让不匹配在启动时直接报错。升级 MMCE 后需要重新核对描述符并重新编译；
- 仅覆盖 MMCE 这三个返回 null 的 helper，其他模组若也有同类问题不在范围内。
