// ArchUnit 示例（Java，测试期执法——应用层事实标准）
// 用法：复制进目标项目 src/test/java，随单测运行，违规即测试失败
// 目录前提：业务按域分包（package-by-feature）——com.<org>.<app>.<域>/{controller,service,repository,dto}
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.library.Architectures.layeredArchitecture;
import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;

@AnalyzeClasses(packages = "com.myproject")
class ArchitectureTest {

    // 域间隔离：域切片默认互不依赖——确需保留的跨域依赖边，链上加 .ignoreDependency(...)
    // 显式豁免（对应"域间依赖单向且显式"的合同要求），并落 ADR 说明这条边
    @ArchTest
    static final ArchRule domain_slices_are_independent = slices()
        .matching("com.myproject.(*)..")
        .should().notDependOnEachOther();

    // 域内分层方向：按域包内子包命名定层，controller -> service -> repository 单向
    @ArchTest
    static final ArchRule layered = layeredArchitecture()
        .consideringAllDependencies()
        .layer("Controller").definedBy("..controller..")
        .layer("Service").definedBy("..service..")
        .layer("Repository").definedBy("..repository..")
        .whereLayer("Controller").mayNotBeAccessedByAnyLayer()
        .whereLayer("Service").mayOnlyBeAccessedByLayers("Controller")
        .whereLayer("Repository").mayOnlyBeAccessedByLayers("Service");

    // 模块内部私有 + .because() 带 ADR 引用——违规者看到的是带原因的失败信息
    // （对已豁免的合法跨域边，此规则仍守住内部私有——豁免只放行 api 包）
    @ArchTest
    static final ArchRule payment_internals_are_private = noClasses()
        .that().resideInAPackage("..order..")
        .should().dependOnClassesThat()
        .resideInAPackage("..payment.internals..")
        .because("payment 内部实现私有，只能经 api 包访问（见 ADR-0003）");

    // 例外唯一门模式：越权能力只能经唯一门调用（见 contract-toolbox R3）
    // @ArchTest
    // static final ArchRule tenant_escape_hatch_is_gated = noClasses()
    //     .that().resideOutsideOfPackage("..tenant.support..")
    //     .should().callMethodWhere(JavaCall.Predicates.target(name(TenantContextHolder.class, "setTenantId")))
    //     .because("租户上下文只能经 TenantContext.runAs 切换（见 ADR-0021，违反=跨租户数据泄漏 P0）");
}
