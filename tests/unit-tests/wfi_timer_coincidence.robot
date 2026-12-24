*** Comments ***
A timer that fires as the CPU executes WFI has to wake it there and then. The
guest sleeps after a busy loop one instruction longer each time, so over a
sweep the WFI meets a 1008-cycle SysTick at every offset, the exact one
included. Its handler counts the ticks at 0x20000004: two seconds at 50 MHz
hold 100000000 / 1008 of them, and a wake that waits for the next timer
event merges two ticks into one.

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
Should Wake On A Timer That Fires At WFI
    Execute Command             mach create
    Execute Command             machine LoadPlatformDescriptionFromString ${PLATFORM}
    Execute Command             cpu PerformanceInMips 50
    Execute Command             sysbus WriteDoubleWord 0x0 0x20001000
    Execute Command             sysbus WriteDoubleWord 0x4 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x8 0x00000041
    Execute Command             sysbus WriteDoubleWord 0xC 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x10 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x14 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x18 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x1C 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x20 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x24 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x28 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x2C 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x30 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x34 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x38 0x00000041
    Execute Command             sysbus WriteDoubleWord 0x3C 0x0000007B
    Execute Command             sysbus WriteDoubleWord 0x40 0xF44F4818
    Execute Command             sysbus WriteDoubleWord 0x44 0x6041717C
    Execute Command             sysbus WriteDoubleWord 0x48 0x60812100
    Execute Command             sysbus WriteDoubleWord 0x4C 0x60012107
    Execute Command             sysbus WriteDoubleWord 0x50 0x5600F04F
    Execute Command             sysbus WriteDoubleWord 0x54 0x60312100
    Execute Command             sysbus WriteDoubleWord 0x58 0x60B16071
    Execute Command             sysbus WriteDoubleWord 0x5C 0x08652401
    Execute Command             sysbus WriteDoubleWord 0x60 0x07E73501
    Execute Command             sysbus WriteDoubleWord 0x64 0xBF00D000
    Execute Command             sysbus WriteDoubleWord 0x68 0xD1FD3D01
    Execute Command             sysbus WriteDoubleWord 0x6C 0x3401BF30
    Execute Command             sysbus WriteDoubleWord 0x70 0x6F96F5B4
    Execute Command             sysbus WriteDoubleWord 0x74 0x2401D1F3
    Execute Command             sysbus WriteDoubleWord 0x78 0x480AE7F1
    Execute Command             sysbus WriteDoubleWord 0x7C 0xF44F6881
    Execute Command             sysbus WriteDoubleWord 0x80 0x1A52727C
    Execute Command             sysbus WriteDoubleWord 0x84 0x5300F04F
    Execute Command             sysbus WriteDoubleWord 0x88 0x428A6819
    Execute Command             sysbus WriteDoubleWord 0x8C 0x601ABF88
    Execute Command             sysbus WriteDoubleWord 0x90 0x31016859
    Execute Command             sysbus WriteDoubleWord 0x94 0x2A646059
    Execute Command             sysbus WriteDoubleWord 0x98 0x6899BF82
    Execute Command             sysbus WriteDoubleWord 0x9C 0x60993101
    Execute Command             sysbus WriteDoubleWord 0xA0 0x00004770
    Execute Command             sysbus WriteDoubleWord 0xA4 0xE000E010
    Execute Command             cpu VectorTableOffset 0x0
    Execute Command             cpu SP 0x20001000
    Execute Command             cpu PC 0x41
    Execute Command             emulation SetAdvanceImmediately true
    Execute Command             emulation SetGlobalQuantum "0.001"
    Execute Command             emulation RunFor "2"
    ${ticks}=  Execute Command  sysbus ReadDoubleWord 0x20000004
    Should Be Equal As Integers  ${ticks}  99206
