/*
 * settings_test: every pane of the Settings window is laid out cleanly; the
 * machine applies at once; an address that is not one keeps the window open;
 * the external FujiNet restarts once when it closes; and the controls still
 * work when it is opened again.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#import "SettingsWindow.h"
#import "settings/SettingsChecks.h"

#include <string.h>

static void test(BOOL window, NSString *config, NSString *data, NSString *folder)
{
    msxsession_paths paths;
    memset(&paths, 0, sizeof paths);
    paths.config_dir = config.fileSystemRepresentation;
    paths.data_dir = data.fileSystemRepresentation;
    paths.fujinet_lib = "";
    msxsession *session = msxsession_new(&paths);
    check(session != NULL, @"a session");
    if (!session) return;

    __block int restarts = 0;
    __block NSInteger machine = -1;
    MsxSettingsWindow *settings = [[MsxSettingsWindow alloc] initWithSession:session
                                                                    machines:@[ @"MSX", @"MSX2", @"MSX2+" ]];
    settings.machine = 1;
    settings.onRestart = ^{ restarts++; };
    settings.onMachine = ^(NSInteger picked) { machine = picked; };

    checkPanes(settings, window, folder, @"msx");
    if (window) {
        [settings showPane:@"Machine"];
        check(choose(settings.pane, @"MSX2+") && machine == 2 && settings.machine == 2,
              @"the machine applies at once");
        [settings.window close];
        check(restarts == 0, @"and restarts nothing later");

        [settings showPane:@"FujiNet"];
        check(toggle(settings.pane, @"Use external FujiNet") && restarts == 0,
              @"nothing restarts while the window is open");
        check(enterText(settings.pane, @"nonsense:") && ![settings mayClose],
              @"an address that is not one keeps the window open");
        [settings.window endSheet:settings.window.attachedSheet];
        check(enterText(settings.pane, @"127.0.0.1:4000") && [settings mayClose], @"a good one does not");
        [settings.window close];
        check(restarts == 1, @"closing restarts once");
        [settings showPane:@"Machine"];
        check(choose(settings.pane, @"MSX") && machine == 0, @"the panes work after the window was closed");
        [settings.window close];
        check(restarts == 1, @"closing with nothing to apply restarts nothing");
    }
    msxsession_free(session);
}

int main(int argc, const char *argv[])
{
    return settingsTestMain(argc, argv, test);
}
