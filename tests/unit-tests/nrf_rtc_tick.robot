*** Comments ***
The nRF52's RTC ticks once its counter runs and its TICK interrupt is enabled,
whichever the software does first. FreeRTOS enables the interrupt and then
starts the counter.

*** Variables ***
${PLATFORM}                     SEPARATOR=\n
...  """
...  rtc: Timers.NRF52840_RTC @ sysbus 0x40011000
...  ${SPACE*4}numberOfEvents: 4
...  """
${START}                        0x40011000
${TICK}                         0x40011100
${INTENSET}                     0x40011304
${PRESCALER}                    0x40011508

*** Keywords ***
Create Counter
    Execute Command             mach create
    Execute Command             machine LoadPlatformDescriptionFromString ${PLATFORM}
    Execute Command             sysbus WriteDoubleWord ${PRESCALER} 31

Should Tick
    Execute Command             emulation RunFor "0.01"
    ${tick}=  Execute Command   sysbus ReadDoubleWord ${TICK}
    Should Be Equal As Integers  ${tick}  1

*** Test Cases ***
Should Tick When The Interrupt Is Enabled Before The Start
    Create Counter
    Execute Command             sysbus WriteDoubleWord ${INTENSET} 1
    Execute Command             sysbus WriteDoubleWord ${START} 1
    Should Tick

Should Tick When The Interrupt Is Enabled After The Start
    Create Counter
    Execute Command             sysbus WriteDoubleWord ${START} 1
    Execute Command             sysbus WriteDoubleWord ${INTENSET} 1
    Should Tick
