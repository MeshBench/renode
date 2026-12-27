*** Comments ***
A system reset clears BASEPRI. The guest raises it to 0x40 and asks for a
reset; started again, it gives SVCall priority 0x80 and calls SVC. The handler
writes 0xAA to 0x20000004, and the HardFault handler 0xEE: a mask left from
before the reset refuses the call, which escalates. It is how a bootloader
entered from a critical section died at its first call.

*** Variables ***
${PLATFORM}                     SEPARATOR=\n
...  """
...  nvic: IRQControllers.NVIC @ sysbus 0xE000E000
...  ${SPACE*4}priorityMask: 0xE0
...  ${SPACE*4}systickFrequency: 50000000
...  ${SPACE*4}IRQ -> cpu@0
...  cpu: CPU.CortexM @ sysbus
...  ${SPACE*4}cpuType: "cortex-m4f"
...  ${SPACE*4}nvic: nvic
...  flash: Memory.MappedMemory @ sysbus 0x0
...  ${SPACE*4}size: 0x10000
...  ram: Memory.MappedMemory @ sysbus 0x20000000
...  ${SPACE*4}size: 0x10000
...  """

*** Test Cases ***
Should Clear BASEPRI On System Reset
    Execute Command             mach create
    Execute Command             machine LoadPlatformDescriptionFromString ${PLATFORM}
    Execute Command             sysbus WriteDoubleWord 0x0 0x20001000
    Execute Command             sysbus WriteDoubleWord 0x4 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x8 0x00000041
    Execute Command             sysbus WriteDoubleWord 0xC 0x0000006F
    Execute Command             sysbus WriteDoubleWord 0x10 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x14 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x18 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x1C 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x20 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x24 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x28 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x2C 0x00000069
    Execute Command             sysbus WriteDoubleWord 0x30 0xBF00BF00
    Execute Command             sysbus WriteDoubleWord 0x34 0xBF00BF00
    Execute Command             sysbus WriteDoubleWord 0x38 0xBF00BF00
    Execute Command             sysbus WriteDoubleWord 0x3C 0xBF00BF00
    Execute Command             sysbus WriteDoubleWord 0x40 0x5600F04F
    Execute Command             sysbus WriteDoubleWord 0x44 0x29016831
    Execute Command             sysbus WriteDoubleWord 0x48 0x2101D008
    Execute Command             sysbus WriteDoubleWord 0x4C 0x21406031
    Execute Command             sysbus WriteDoubleWord 0x50 0x8811F381
    Execute Command             sysbus WriteDoubleWord 0x54 0x49084807
    Execute Command             sysbus WriteDoubleWord 0x58 0xE7FE6001
    Execute Command             sysbus WriteDoubleWord 0x5C 0xF04F4807
    Execute Command             sysbus WriteDoubleWord 0x60 0x60014100
    Execute Command             sysbus WriteDoubleWord 0x64 0xE7FEDF01
    Execute Command             sysbus WriteDoubleWord 0x68 0x607121AA
    Execute Command             sysbus WriteDoubleWord 0x6C 0x21EE4770
    Execute Command             sysbus WriteDoubleWord 0x70 0xE7FE6071
    Execute Command             sysbus WriteDoubleWord 0x74 0xE000ED0C
    Execute Command             sysbus WriteDoubleWord 0x78 0x05FA0004
    Execute Command             sysbus WriteDoubleWord 0x7C 0xE000ED1C
    Execute Command             cpu VectorTableOffset 0x0
    Execute Command             cpu SP 0x20001000
    Execute Command             cpu PC 0x41
    Execute Command             emulation RunFor "0.1"
    ${again}=  Execute Command  sysbus ReadDoubleWord 0x20000000
    Should Be Equal As Integers  ${again}  1
    ${took}=  Execute Command   sysbus ReadDoubleWord 0x20000004
    Should Be Equal As Integers  ${took}  0xAA
