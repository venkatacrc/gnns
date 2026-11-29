// Your other apps: Simple Pomo takes a module as its focus task, and some modules point to the
// course that goes deeper. `path` is appended to the app's web URL (GPU Kernels opens #lesson/<id>).
(function (GNN) {
    'use strict';
    GNN.apps = {
        simple_pomo: { name: 'Simple Pomo', icon: '🍅', web: 'https://venkatacrc.github.io/simple_pomo/docs/', mac: 'simplepomo://focus' },
        gpukernels: { name: 'GPU Kernels', icon: '⚡', web: 'https://venkatacrc.github.io/gpukernels/' },
        hstuapp: { name: 'HSTU Cards', icon: '🎯', web: 'https://github.com/venkatacrc/hstuapp' },
    };

    GNN.deeper = {
        m04: [
            { app: 'hstuapp', title: 'Modules 01 and 02: recsys foundations, then generative recommenders (HSTU), which model sequences instead of graphs' },
            { app: 'gpukernels', path: '#lesson/09', title: 'Lesson 09: train HSTU on MovieLens-1M' },
        ],
        m05: [
            { app: 'hstuapp', title: 'Module 03: a toy HSTU from scratch, scored with the same recall and NDCG' },
        ],
        m08: [
            { app: 'gpukernels', path: '#lesson/06', title: 'Lesson 06: HSTU attention forward, a jagged fused attention kernel' },
            { app: 'hstuapp', title: 'Module 02: generative recommenders (HSTU), attention over user histories' },
        ],
        m10: [
            { app: 'gpukernels', path: '#lesson/10', title: 'Lesson 10: serve with Triton Inference Server' },
            { app: 'gpukernels', path: '#lesson/11', title: 'Lesson 11: system optimisation' },
            { app: 'hstuapp', title: 'Module 06: toy inference, latency and throughput for a sequential recommender' },
        ],
    };
})(window.GNN);
