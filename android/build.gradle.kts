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
            val androidExtension = extensions.findByName("android")
            val namespaceSetter = androidExtension?.javaClass?.methods?.firstOrNull {
                it.name == "setNamespace" && it.parameterCount == 1
            }
            namespaceSetter?.invoke(androidExtension, "com.lucasjosino.on_audio_query")

            // Align the legacy plugin's Java compile target with Kotlin/JVM 17.
            val compileOptions = androidExtension?.javaClass?.methods
                ?.firstOrNull { it.name == "getCompileOptions" && it.parameterCount == 0 }
                ?.invoke(androidExtension)
            val java17 = org.gradle.api.JavaVersion.VERSION_17
            compileOptions?.javaClass?.methods
                ?.firstOrNull { it.name == "setSourceCompatibility" && it.parameterCount == 1 }
                ?.invoke(compileOptions, java17)
            compileOptions?.javaClass?.methods
                ?.firstOrNull { it.name == "setTargetCompatibility" && it.parameterCount == 1 }
                ?.invoke(compileOptions, java17)
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
