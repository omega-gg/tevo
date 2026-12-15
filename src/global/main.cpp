//=================================================================================================
/*
    Copyright (C) 2024-2026 tevo authors united with omega. <http://omega.gg/about>

    Author: Benjamin Arnaud. <http://bunjee.me> <bunjee@omega.gg>

    This file is part of tevo.

    - GNU General Public License Usage:
    This file may be used under the terms of the GNU General Public License version 3 as published
    by the Free Software Foundation and appearing in the LICENSE.md file included in the packaging
    of this file. Please review the following information to ensure the GNU General Public License
    requirements will be met: https://www.gnu.org/licenses/gpl.html.

    - Private License Usage:
    tevo licensees holding valid private licenses may use this file in accordance with the private
    license agreement provided with the Software or, alternatively, in accordance with the terms
    contained in written agreement between you and tevo authors. For further information contact us
    at contact@omega.gg.
*/
//=================================================================================================

// Sk includes
#ifdef QT_6
#include <WApplication>
#else
#include <WCoreApplication>
#endif

// Application includes
#include <ControllerCore.h>

//-------------------------------------------------------------------------------------------------
// Static variables

static const QString VERSION = "1.0.0-1";

//-------------------------------------------------------------------------------------------------
// Functions
//-------------------------------------------------------------------------------------------------

int main(int argc, char * argv[])
{
#ifdef QT_6
    // NOTE: The view of WLoaderWeb requires a gui application.
    QCoreApplication * application = WApplication::create(argc, argv, Sk::Multiple);
#else
    QCoreApplication * application = WCoreApplication::create(argc, argv);
#endif

    if (application == NULL) return 0;

    W_CREATE_CONTROLLER(ControllerCore);

    int code = core->run(argc, argv);

    if (code == -1)
    {
        int result = application->exec();

        delete application;

        return result;
    }
    else return code;
}
