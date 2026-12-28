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

        // finalizeDsl runs after the plugin's android {} block has configured
        // its library DSL, but before AGP reads compileSdk for variant creation.
        extensions.findByType(
            com.android.build.api.variant.LibraryAndroidComponentsExtension::class.java
        )?.finalizeDsl { libraryExtension ->
            libraryExtension.compileSdk = 36
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
