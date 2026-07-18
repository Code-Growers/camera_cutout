package tech.codegrowers.camera_cutout

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.mockito.Mockito.mock
import org.mockito.Mockito.verify
import kotlin.test.Test

internal class CameraCutoutPluginTest {
    @Test
    fun getInfoWithoutActivityReturnsError() {
        val plugin = CameraCutoutPlugin()
        val result = mock(MethodChannel.Result::class.java)

        plugin.onMethodCall(MethodCall("getInfo", null), result)

        verify(result).error(
            "activity_unavailable",
            "Camera cutout geometry requires an attached activity.",
            null,
        )
    }

    @Test
    fun unknownMethodIsNotImplemented() {
        val plugin = CameraCutoutPlugin()
        val result = mock(MethodChannel.Result::class.java)

        plugin.onMethodCall(MethodCall("unknown", null), result)

        verify(result).notImplemented()
    }
}
