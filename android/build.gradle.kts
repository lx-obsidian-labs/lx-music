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

    plugins.withId("com.android.library") {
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

// Apply after every plugin project has completed its own Android DSL setup.
// Some Flutter plugins set compileSdk=34 in their own build files; configuring
// only when the Android plugin is first applied is too early and gets overwritten.
gradle.projectsEvaluated {
    allprojects {
        extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)
            ?.compileSdk = 36
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
