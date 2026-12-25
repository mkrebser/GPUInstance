using System.Collections.Generic;
using UnityEngine;

namespace GPUInstanceTest
{
    // The instancer borrows caller-supplied meshes and materials. Each demo
    // keeps ownership of its generated assets until the instancer is released.
    internal sealed class DemoResources : System.IDisposable
    {
        readonly List<Object> owned = new List<Object>();

        internal T Own<T>(T asset) where T : Object
        {
            owned.Add(asset);
            return asset;
        }

        public void Dispose()
        {
            foreach (var asset in owned) Object.Destroy(asset);
            owned.Clear();
        }
    }
}
