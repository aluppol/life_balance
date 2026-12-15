plugins {
    id("lifebalance.java-conventions")
}

val libs = the<VersionCatalogsExtension>().named("libs")

dependencies {
    implementation(platform(libs.findLibrary("spring-boot-dependencies").get()))
    implementation(platform(libs.findLibrary("jackson2-bom").get()))
    testImplementation(libs.findLibrary("spring-boot-starter-test").get())
}
