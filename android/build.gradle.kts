allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")

    // AndroidX metadata for current Flutter plugins requires API 36.
    // Configure the Android library DSL directly; reflective setter lookup
    // silently missed the AGP 9 library extension and left plugins on API 34.
    plugins.withId("com.android.library") {
        extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)
            ?.compileSdk = 36

        if (name == "on_audio_query_android") {
            extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)
                ?.namespace = "com.lucasjosino.on_audio_query"

            extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)
                ?.compileOptions?.apply {
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
