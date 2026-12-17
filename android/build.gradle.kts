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
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
