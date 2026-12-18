allprojects {
    repositories {
        google()
        mavenCentral()
        maven {
            url = uri("https://github.com/jitsi/jitsi-maven-repository/raw/master/releases")
        }
        maven {
            url = uri("https://www.jitpack.io")
        }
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
    if (name == "jitsi_meet_flutter_sdk") {
        afterEvaluate {
            extensions.findByName("android")?.let { androidExt ->
                val targetCompileSdk = 36
                val setCompileSdk = androidExt.javaClass.methods.firstOrNull { method ->
                    method.name == "setCompileSdk" &&
                        method.parameterCount == 1 &&
                        (method.parameterTypes[0] == Int::class.javaObjectType ||
                            method.parameterTypes[0] == Int::class.javaPrimitiveType)
                }
                if (setCompileSdk != null) {
                    setCompileSdk.invoke(androidExt, targetCompileSdk)
                } else {
                    val compileSdkVersion = androidExt.javaClass.methods.firstOrNull { method ->
                        method.name == "compileSdkVersion" &&
                            method.parameterCount == 1 &&
                            method.parameterTypes[0] == Int::class.javaPrimitiveType
                    }
                    compileSdkVersion?.invoke(androidExt, targetCompileSdk)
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
