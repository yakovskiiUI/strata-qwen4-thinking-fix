import sys
sys.path.insert(0, r"C:\Users\KAIRON\AppData\Local\Strata\components\control\0.1.78")
import strata_control.qwen4_family as fam
import serve.qwen4_dialect as dia
print("EOS_IDS диалекта:", dia.EOS_IDS)
print("--eos в списке разрешённых:", "--eos" in fam.STRATA_SERVE_FLAGS)
print("--eos-ids в списке разрешённых:", "--eos-ids" in fam.STRATA_SERVE_FLAGS)
print("--eos-ids в «скрытых» (gated):", "--eos-ids" in fam.STRATA_SERVE_GATED)
key = getattr(fam, "REASONING_BUDGET_CONFIG_KEY", None)
print("ключ потолка думок в семейном модуле:", key)
for name in dir(fam):
    v = getattr(fam, name)
    if isinstance(v, str) and "budget" in v.lower() and len(v) < 40:
        print("  ", name, "=", v)