/*
 * MsxSettingsWindow -- see SettingsWindow.h.
 *
 * The machine is the Machine menu's choice, and applies at once. The external
 * FujiNet, the same keys as in the other frontends, restarts the session when
 * the window closes.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#import "SettingsWindow.h"

#import "help/HelpWindow.h"

FUJI_SETTINGS_STORE(store, msxsession);

@implementation MsxSettingsWindow {
    NSArray<NSString *> *_machines;
    NSPopUpButton *_machineList;
}

+ (NSArray<NSString *> *)paneNames { return @[ @"Machine", @"FujiNet" ]; }

- (instancetype)initWithSession:(msxsession *)session machines:(NSArray<NSString *> *)machines
{
    self = [super initWithSession:session store:&store pads:NULL];
    if (!self) return nil;
    _machines = [machines copy];
    self.holdsBadAddress = YES;
    return self;
}

- (NSButton *)helpButton { return MsxHelpButton(nil); }
- (void)setHelpContext:(NSString *)context { MsxSetHelpContext(self.window, context); }

- (void)setMachine:(NSInteger)machine
{
    _machine = machine;
    [_machineList selectItemAtIndex:machine];
}

- (void)machinePicked:(NSPopUpButton *)sender
{
    _machine = sender.indexOfSelectedItem;
    if (_onMachine) _onMachine(_machine);
}

- (NSView *)buildPane:(NSString *)name
{
    FujiSettingsForm *form = [self form];
    if ([name isEqual:@"Machine"]) {
        _machineList = FujiSettingsPopUp(_machines, _machine, self, @selector(machinePicked:));
        [_machineList selectItemAtIndex:_machine];
        [form addLabel:@"Machine" control:_machineList];
        [form addNote:@"Applies at once: the session starts again on the machine picked. It is in the "
                      @"Machine menu too."];
        return form;
    }
    [self addExternal:@"127.0.0.1:65505" into:form];
    [form addNote:@"Where the other FujiNet listens: its [BOIP] port."];
    [form beginGroup];
    [form addNote:@"These restart the session when this window closes."];
    [form beginGroup];
    [self addWebUIInto:form];
    return form;
}
@end
