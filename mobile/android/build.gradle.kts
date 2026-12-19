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
val targetPluginCompileSdk = 36

subprojects {
    // Workaround for camera_android_camerax 0.6.30 with Gradle 9:
    // CameraX camera-core 1.5.3 exposes androidx.concurrent:concurrent-futures
    // as a runtime dependency, omitting CallbackToFutureAdapter from the Java
    // compile classpath.
    if (name == "camera_android_camerax") {
        plugins.withId("com.android.library") {
            dependencies.add(
                "implementation",
                "androidx.concurrent:concurrent-futures:1.2.0",
            )
        }
    }

    // Ensure Flutter Android library plugins (e.g. geocoding_android, which
    // hardcodes compileSdk 33) compile against API 36 using AGP's supported
    // finalizeDsl hook (before AGP locks compileSdk), without changing minSdk
    // or targetSdk.
    plugins.withId("com.android.library") {
        extensions.configure(
            com.android.build.api.variant.LibraryAndroidComponentsExtension::class.java,
        ) {
            finalizeDsl { extension ->
                if ((extension.compileSdk ?: 0) < targetPluginCompileSdk) {
                    extension.compileSdk = targetPluginCompileSdk
                }
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
