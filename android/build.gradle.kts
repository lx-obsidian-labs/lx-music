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
        // Configure after the plugin's own build.gradle has run; otherwise its
        // android { compileSdk = 34 } block can overwrite this value.
        project.afterEvaluate {
            val androidExtension = extensions.findByName("android")

            // Some Flutter plugins still declare compileSdk 34 even when the
            // app itself compiles against API 36. Enforce API 36 on every
            // Android library so AAR metadata checks use a consistent SDK.
            val compileSdkSetter = androidExtension?.javaClass?.methods?.firstOrNull {
                it.name == "setCompileSdk" &&
                    it.parameterCount == 1 &&
                    (it.parameterTypes[0] == Int::class.javaPrimitiveType ||
                        it.parameterTypes[0] == Int::class.javaObjectType)
            } ?: androidExtension?.javaClass?.methods?.firstOrNull {
                it.name == "compileSdkVersion" &&
                    it.parameterCount == 1 &&
                    (it.parameterTypes[0] == Int::class.javaPrimitiveType ||
                        it.parameterTypes[0] == Int::class.javaObjectType)
            }

            check(compileSdkSetter != null) {
                "Unable to set compileSdk 36 for Android library module $path"
            }
            compileSdkSetter.invoke(androidExtension, 36)

            if (name == "on_audio_query_android") {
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
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
