## Istio Canary Deployment – sample-api (v1 → v2)

This lab demonstrates a simple canary rollout on GKE using Istio.

### Traffic Flow

- GCLB → `istio-ingressgateway` (LoadBalancer, EXTERNAL-IP)
- Istio Gateway (`sample-api-gateway`, `istio-system`)
- VirtualService (`sample-api-vs`, `istio-system`)
- Service `sample-api` (`canary-demo` namespace)
- Deployments:
  - `sample-api-v1` (label: `version: v1`)
  - `sample-api-v2` (label: `version: v2`)

### Canary Steps

1. **100/0 – Baseline**
   - All traffic → v1
   - Manifest: `sample-api-vs-100-0.yaml`
   - Validation:
     ```bash
     for i in {1..10}; do curl -s http://<EXTERNAL-IP>/ ; echo ; done
     # Expect: "Hello from sample-api v1"
     ```

2. **90/10 – Start canary**
   - 90% → v1, 10% → v2
   - Manifest: `sample-api-vs-90-10.yaml`
   - Validation (approximate distribution):
     ```bash
     rm -f result-90-10.log
     for i in {1..50}; do curl -s http://<EXTERNAL-IP>/ >> result-90-10.log; echo >> result-90-10.log; done

     grep "v1" result-90-10.log | wc -l
     grep "v2" result-90-10.log | wc -l
     # Example: v1 ≈ 47, v2 ≈ 3
     ```

3. **50/50 – Mid rollout**
   - 50% → v1, 50% → v2
   - Manifest: `sample-api-vs-50-50.yaml`
   - Validation:
     ```bash
     rm -f result-50-50.log
     for i in {1..50}; do curl -s http://<EXTERNAL-IP>/ >> result-50-50.log; echo >> result-50-50.log; done

     grep "v1" result-50-50.log | wc -l
     grep "v2" result-50-50.log | wc -l
     # Example: v1 ≈ 25, v2 ≈ 25
     ```

4. **0/100 – Full cutover**
   - 0% → v1, 100% → v2
   - Manifest: `sample-api-vs-0-100.yaml`
   - Validation:
     ```bash
     for i in {1..20}; do curl -s http://<EXTERNAL-IP>/ ; echo ; done
     # Expect: "Hello from sample-api v2"
     ```

This pattern can be reused for real-world services by replacing the `sample-api` deployment with your own application and wiring it behind the same Istio routing structure.