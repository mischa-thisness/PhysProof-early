
namespace V920
def v1Out : String := "META/s920-cache-defect-reach/verify/out/control"
def v2Out : String := "META/s920-cache-defect-reach/verify/out/control"
def vcOut : String := "META/s920-cache-defect-reach/verify/out/control"
def namedControls : Array Name := #[`VS00, `VS00.mk, `cS00, `VQ00, `VQ00.mk, `cQ00, `VN00, `VN00.mk]
def projScope (m : Name) : Bool := m.getRoot == `VerifyScratch
end V920

