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
        // Android Components exposes finalizeDsl after each plugin's own
        // android {} block has configured the library, but before variants
        // and AAR metadata checks are created. This avoids late afterEvaluate
        // mutations and aligns every Android library with the app's API 36.
        val androidComponents = extensions.findByName("androidComponents")
        val actionClass = org.gradle.api.Action::class.java
        val finalizeDsl = androidComponents?.javaClass?.methods?.firstOrNull {
            it.name == "finalizeDsl" &&
                it.parameterCount == 1 &&
                it.parameterTypes[0].isAssignableFrom(actionClass)
        }
        check(finalizeDsl != null) {
            "Android Components finalizeDsl(Action) API not found for module $path"
        }

        val modulePath = path
        val enforceCompileSdk = object : org.gradle.api.Action<Any> {
            override fun execute(androidExtension: Any) {
                val extensionClass = androidExtension.javaClass
                val compileSdkSetter = extensionClass.methods.firstOrNull {
                    it.name == "setCompileSdk" &&
                        it.parameterCount == 1 &&
                        (it.parameterTypes[0] == Int::class.javaPrimitiveType ||
                            it.parameterTypes[0] == Int::class.javaObjectType)
                } ?: extensionClass.methods.firstOrNull {
                    it.name == "compileSdkVersion" &&
                        it.parameterCount == 1 &&
                        (it.parameterTypes[0] == Int::class.javaPrimitiveType ||
                            it.parameterTypes[0] == Int::class.javaObjectType)
                }

                check(compileSdkSetter != null) {
                    "Unable to set compileSdk 36 for Android library module $modulePath"
                }
                compileSdkSetter.invoke(androidExtension, 36)
            }
        }
        finalizeDsl.invoke(androidComponents, enforceCompileSdk)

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
