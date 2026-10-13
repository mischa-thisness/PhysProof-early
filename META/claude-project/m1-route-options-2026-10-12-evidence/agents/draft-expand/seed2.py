import lead
k, m, mu, se = lead.est(5, 5, n=400000, batches=30, seed=7)
print(f"(5,5) seed7 k={k} K={mu:+.6f} +- {se:.6f} z={mu/se:+.1f} exact=-1/512={-1/512:.6f}", flush=True)
