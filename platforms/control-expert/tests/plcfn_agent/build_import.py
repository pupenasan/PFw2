"""Build native Control Expert exchange XML; no VM/project mutation."""
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent
STAMP = 'dt#2026-11-25-00:00:00'

def variable(parent, name, kind, comment=None):
    node = ET.SubElement(parent, 'variables', name=name, typeName=kind)
    if comment:
        ET.SubElement(node, 'comment').text = comment
    return node

tree = ET.Element('STExchangeFile')
ET.SubElement(tree, 'fileHeader', company='PFw2', product='Control Expert V16.4',
              dateTime='date_and_time#2026-11-25-0:0:0',
              content='Structured source file', DTDVersion='41')
ET.SubElement(tree, 'contentHeader', name='PFw2_TEST_AGENT', version='0.0.001')
types = {
    'TEST_AGENT_CTRL': [('REQ_ID', 'UDINT'), ('CMD', 'UINT'), ('TEST_CODE', 'UINT')],
    'TEST_AGENT_REPORT': [
        ('REVISION', 'UDINT'), ('ACK_ID', 'UDINT'), ('REQ_ERROR', 'UINT'),
        ('RUN_ID', 'UDINT'), ('TEST_ID', 'UINT'), ('STATE', 'UINT'),
        ('STEP1', 'UINT'), ('ERROR_ID', 'UINT'), ('EXPECTED', 'UINT'),
        ('ACTUAL', 'UINT'), ('CHECKS', 'UINT'), ('SEQUENCE_ERRORS', 'UDINT')],
    'TEST_AGENT_DATA': [('CTRL', 'TEST_AGENT_CTRL'), ('REPORT', 'TEST_AGENT_REPORT')],
}
for name, fields in types.items():
    ddt = ET.SubElement(tree, 'DDTSource', DDTName=name, version='0.01', dateTime=STAMP)
    struct = ET.SubElement(ddt, 'structure')
    for field, kind in fields:
        variable(struct, field, kind)
fb = ET.SubElement(tree, 'FBSource', nameOfFBType='PLCFN_TEST_AGENT',
                   version='0.01', dateTime=STAMP)
ET.SubElement(fb, 'comment').text = 'PFw2 test agent. Initial command transport test; build/runtime validation pending.'
inputs = ET.SubElement(fb, 'inputParameters')
for pin, (name, kind) in enumerate([('ENABLE', 'BOOL'), ('PHASE', 'UINT')], 1):
    v = variable(inputs, name, kind)
    ET.SubElement(v, 'attribute', name='PositionPin', value=str(pin))
inouts = ET.SubElement(fb, 'inOutParameters')
for pin, (name, kind) in enumerate([
    ('PLC', 'PLC_CFG'), ('HMI', 'PLC_HMI'),
    ('CTRL', 'TEST_AGENT_CTRL'), ('REPORT', 'TEST_AGENT_REPORT')], 3):
    v = variable(inouts, name, kind)
    ET.SubElement(v, 'attribute', name='PositionPin', value=str(pin))
private = ET.SubElement(fb, 'privateLocalVariables')
for name, kind in [('NextPhase', 'UINT'), ('ExpectedPhase', 'UINT'), ('PhaseOK', 'BOOL'),
                   ('SequenceFault', 'BOOL'), ('Code', 'UINT')]:
    variable(private, name, kind)
for name in ['Control', 'Test_Command', 'Publish']:
    section = ET.SubElement(fb, 'FBProgram', name=name)
    ET.SubElement(section, 'STSource').text = (ROOT / f'{name}.st').read_text(encoding='utf-8')
data = ET.SubElement(tree, 'dataBlock')
variable(data, 'PFW_TEST_AGENT', 'PLCFN_TEST_AGENT', 'Call same instance at BEGIN and END of MAST')
variable(data, 'PFWTEST', 'TEST_AGENT_DATA', 'OPC: write CTRL only; read REPORT')
ET.indent(tree, space='  ')
ET.ElementTree(tree).write(ROOT / 'PLCFN_TEST_AGENT.xst', encoding='utf-8', xml_declaration=True)
print('Built PLCFN_TEST_AGENT.xst (DDTs + DFB + instances; no application sections)')
