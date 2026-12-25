using UnityEngine;
using UnityEngine.Rendering;

namespace GPUInstanceTest
{
    // These sample scenes ship without baked lighting data. Populate the
    // ambient probe once so shaded surfaces receive light from the skybox.
    [DisallowMultipleComponent]
    public sealed class DemoSkyLighting : MonoBehaviour
    {
        void Start()
        {
            if (gameObject.scene == UnityEngine.SceneManagement.SceneManager.GetActiveScene() &&
                RenderSettings.ambientMode == AmbientMode.Skybox && RenderSettings.skybox != null)
                DynamicGI.UpdateEnvironment();
        }
    }
}
