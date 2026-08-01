

from .types import ProgramList, Program, Native

progs = ProgramList()

# Register only the Antigravity IDE
progs += Program('antigravity-ide', 'Antigravity',
                 Native('/opt/antigravity/antigravity-ide'),
                 supports_files=True)
