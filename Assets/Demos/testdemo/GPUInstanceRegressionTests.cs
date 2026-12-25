#if UNITY_EDITOR
using System;
using GPUInstance;
using UnityEngine;
using UnityEngine.Rendering;

namespace GPUInstanceTest
{
    public static class GPUInstanceRegressionTests
    {
        static void Check(bool ok, string message)
        {
            if (!ok) throw new InvalidOperationException(message);
        }

        static void Reject<T>(Action action) where T : Exception
        {
            try { action(); }
            catch (T) { return; }
            throw new InvalidOperationException("Expected " + typeof(T).Name);
        }

        [UnityEditor.MenuItem("Tools/GPUInstance/Run regression tests")]
        public static void Run()
        {
            var ids = new instancemesh.InstanceIDGenerator(1);
            int first = ids.GetNewID();
            Reject<Exception>(() => ids.GetNewID());
            Check(ids.InstanceCount == 1, "Overflow changed the count");
            ids.ReleaseID(first);
            Reject<InvalidOperationException>(() => ids.ReleaseID(first));
            Check(ids.GetNewID() == first && ids.InstanceCount == 1, "ID reuse");

            var deltas = new InstanceMeshDeltaBuffer<instancemesh.instance_delta>(64, 64, 8, true);
            var d = new instancemesh.instance_delta { id = 64, groupID = 1, DirtyFlags = DirtyFlag.All };
            deltas.UpdateInstance(d, false);
            deltas.UpdateInstance(d, false);
            Check(deltas.NumInstancesForGroup(1) == 1, "Duplicate update");
            using (var buffer = new ComputeBuffer(64, instancemesh.instance_delta.kByteStride))
            using (var cmd = new CommandBuffer())
            {
                Check(deltas.UpdateComputeBuffer(buffer, cmd) == 1, "Delta coalescing");
                Graphics.ExecuteCommandBuffer(cmd);
            }
            d.groupID = 2;
            deltas.UpdateInstance(d, false);
            Check(deltas.NumInstancesForGroup(1) == 0 && deltas.NumInstancesForGroup(2) == 1, "Group transfer");
            deltas.UpdateInstance(d, true, 2);
            Check(deltas.NumInstancesForGroup(2) == 0 && deltas.IndirectBufferInstanceCount == 0, "Group deletion");

            var h = new InstanceHierarchyMap(64, 64, 3, 64);
            h.SetParent(1, 0);
            h.SetParent(2, 1);
            h.SetParent(3, 2);
            h.SetParent(4, 0);
            Reject<ArgumentException>(() => h.SetParent(1, 2));
            Reject<ArgumentException>(() => h.SetParent(1, 4));
            Check(h.GetHierarchyData(1).depth == 0 && h.GetHierarchyData(3).depth == 2, "Failed reparent mutated hierarchy");
            h.Delete(1);
            Check(h.GetHierarchyData(2).depth == 0 && h.GetHierarchyData(3).depth == 1, "Orphan depth");

            var uploads = new InstanceHierarchyMap(64, 64, 3, 64);
            for (int i = 1; i <= 129; i++) uploads.SetParent(i, 0);
            using (var gpu = new ComputeBuffer(64, InstanceHierarchyMap.kHierarchyDeltaStride))
            using (var cmd = new CommandBuffer())
            {
                var data = new InstanceHierarchyMap.hierarchy_delta[64];
                int next = 1;
                foreach (var expected in new[] {64, 64, 1, 0})
                {
                    int count = uploads.UpdateBuffer(gpu, cmd);
                    Check(count == expected, "Hierarchy batch size");
                    if (count == 0) break;
                    Graphics.ExecuteCommandBuffer(cmd);
                    cmd.Clear();
                    gpu.GetData(data, 0, 0, count);
                    for (int i = 0; i < count; i++)
                        Check(data[i].instance_id == next++, "Hierarchy GPU upload order");
                }
            }
            Debug.Log("GPUInstance regression tests passed");
        }
    }
}
#endif
