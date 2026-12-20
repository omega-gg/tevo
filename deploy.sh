#!/bin/sh
set -e

#--------------------------------------------------------------------------------------------------
# Settings
#--------------------------------------------------------------------------------------------------

target="tevo"

Sky="../Sky"

backend="../backend"

#--------------------------------------------------------------------------------------------------
# environment

compiler_win="mingw"

qt="qt6"

player="ffmpeg"

#--------------------------------------------------------------------------------------------------
# Functions
#--------------------------------------------------------------------------------------------------

deployMacOS()
{
    installMacOS "$target" ""

    if [ -f "QtWebEngineProcess" ]; then

        installMacOS "QtWebEngineProcess" ""
    fi

    for file in *.dylib; do

        [ -e "$file" ] || continue

        installMacOS "$file" ""
    done

    $find platforms \
          imageformats \
          tls \
          multimedia \
          webview \
          QtQuick \
          QtQml \
          QtMultimedia \
          QtWebView \
          QtWebEngine \
          QtWebChannel \
    -name "*.dylib" | while read -r plugin; do

        case "$plugin" in
            */*/*/*) path="../../../" ;;
            */*/*)   path="../../"    ;;
            *)       path="../"       ;;
        esac

        installMacOS "$plugin" "$path"
    done
}

installMacOS()
{
    list=$(otool -L "$1" | grep -o "Qt[A-Za-z0-9]*\.framework" | sed 's/\.framework//' | sort -u)

    for library in $list; do

        install_name_tool -change "@rpath/$library.framework/Versions/$qx/$library" \
                                  "@loader_path/${2}${library}.dylib" "$1" 2>/dev/null
    done
}

#--------------------------------------------------------------------------------------------------
# Syntax
#--------------------------------------------------------------------------------------------------

if [ $# != 1 -a $# != 2 ] \
   || \
   [ $1 != "win32" -a $1 != "win64" -a $1 != "macOS" -a $1 != "linux" -a $1 != "android" ] \
   || \
   [ $# = 2 -a "$2" != "clean" ]; then

    echo "Usage: deploy <win32 | win64 | macOS | linux | android> [clean]"

    exit 1
fi

#--------------------------------------------------------------------------------------------------
# Configuration
#--------------------------------------------------------------------------------------------------

if [ $1 = "win32" -o $1 = "win64" ]; then

    os="windows"

    compiler="$compiler_win"
else
    os="default"

    compiler="default"
fi

if [ $qt = "qt5" ]; then

    QtX="Qt5"

    qx="5"

elif [ $qt = "qt6" ]; then

    QtX="Qt6"

    if [ $1 = "macOS" ]; then

        qx="A"
    else
        qx="6"
    fi
fi

if [ $player = "ffmpeg" -a $qt = "qt6" ]; then

    engine="ffmpeg"
else
    engine="vlc"
fi

# NOTE windows: Ensure we use the proper find.
if [ -x /usr/bin/find ]; then

    find="/usr/bin/find"
else
    find="find"
fi

#--------------------------------------------------------------------------------------------------
# Clean
#--------------------------------------------------------------------------------------------------

echo "CLEANING"

rm -rf deploy/*

touch deploy/.gitignore

if [ "$2" = "clean" ]; then

    exit 0
fi

echo ""

#--------------------------------------------------------------------------------------------------
# Bundle
#--------------------------------------------------------------------------------------------------

if [ $1 = "macOS" ]; then

    cp -r bin/$target.app deploy

    deploy="deploy/$target.app/Contents/MacOS"
else
    deploy="deploy"
fi

#--------------------------------------------------------------------------------------------------
# Sky
#--------------------------------------------------------------------------------------------------

echo "DEPLOYING Sky"
echo "-------------"

cd "$Sky"

sh deploy.sh $1 tools

cd -

path="$Sky/deploy"

#--------------------------------------------------------------------------------------------------
# Qt
#--------------------------------------------------------------------------------------------------

if [ $os = "windows" ]; then

    if [ $compiler = "mingw" ]; then

        cp "$path"/libgcc_s_*-1.dll    $deploy
        cp "$path"/libstdc++-6.dll     $deploy
        cp "$path"/libwinpthread-1.dll $deploy
    else
        cp "$path"/vcruntime140*.dll $deploy
        cp "$path"/msvcp140*.dll     $deploy
    fi

    if [ $qt = "qt4" ]; then

        cp "$path"/QtCore4.dll        $deploy
        cp "$path"/QtGui4.dll         $deploy
        cp "$path"/QtNetwork4.dll     $deploy
        cp "$path"/QtScript4.dll      $deploy
        cp "$path"/QtXml4.dll         $deploy
        cp "$path"/QtXmlPatterns4.dll $deploy
    else
        if [ $qt = "qt6" ]; then

            mkdir -p $deploy/platforms
            mkdir -p $deploy/tls
            mkdir -p $deploy/webview

            mkdir -p $deploy/QtQuick
            mkdir -p $deploy/QtQml/WorkerScript
        fi

        cp "$path/$QtX"Core.dll    $deploy
        cp "$path/$QtX"Gui.dll     $deploy
        cp "$path/$QtX"Network.dll $deploy
        cp "$path/$QtX"Qml.dll     $deploy
        cp "$path/$QtX"Xml.dll     $deploy

        if [ $qt = "qt5" ]; then

            cp "$path/$QtX"XmlPatterns.dll $deploy
        else
            cp "$path/$QtX"Core5Compat.dll     $deploy
            cp "$path/$QtX"OpenGL.dll          $deploy
            cp "$path/$QtX"Quick.dll           $deploy
            cp "$path/$QtX"Widgets.dll         $deploy
            cp "$path/$QtX"QmlMeta.dll         $deploy
            cp "$path/$QtX"QmlModels.dll       $deploy
            cp "$path/$QtX"QmlWorkerScript.dll $deploy
            cp "$path/$QtX"WebView*.dll        $deploy

            # NOTE: FFmpeg plays its audio through Qt Multimedia.
            if [ $engine = "ffmpeg" ]; then

                cp "$path/$QtX"Concurrent.dll $deploy
                cp "$path/$QtX"Multimedia.dll $deploy
            fi

            cp "$path"/platforms/qwindows.dll $deploy/platforms

            cp "$path"/tls/qopensslbackend.dll  $deploy/tls
            cp "$path"/tls/qschannelbackend.dll $deploy/tls

            cp "$path"/webview/qtwebview_webview2.dll $deploy/webview

            if [ $compiler = "mingw" ]; then

                cp "$path"/WebView2Loader.dll $deploy
            fi

            cp "$path"/QtQuick/qtquick2plugin.dll $deploy/QtQuick
            cp "$path"/QtQuick/qmldir             $deploy/QtQuick

            cp "$path"/QtQml/WorkerScript/workerscriptplugin.dll $deploy/QtQml/WorkerScript
            cp "$path"/QtQml/WorkerScript/qmldir                 $deploy/QtQml/WorkerScript

            cp -r "$path"/QtWebView $deploy
        fi
    fi

elif [ $1 = "macOS" ]; then

    if [ $qt != "qt4" ]; then

        if [ $qt = "qt6" ]; then

            mkdir -p $deploy/platforms
            mkdir -p $deploy/tls
            mkdir -p $deploy/webview

            mkdir -p $deploy/QtQuick
            mkdir -p $deploy/QtQml/WorkerScript
        fi

        # FIXME Qt 5.14 macOS: We have to copy qt.conf to avoid a segfault.
        cp "$path"/qt.conf $deploy

        cp "$path"/QtCore.dylib    $deploy
        cp "$path"/QtGui.dylib     $deploy
        cp "$path"/QtNetwork.dylib $deploy
        cp "$path"/QtQml.dylib     $deploy
        cp "$path"/QtXml.dylib     $deploy
        cp "$path"/QtDBus.dylib    $deploy

        if [ $qt = "qt5" ]; then

            cp "$path"/QtXmlPatterns.dylib $deploy
        else
            cp "$path"/QtCore5Compat.dylib     $deploy
            cp "$path"/QtOpenGL.dylib          $deploy
            cp "$path"/QtQuick.dylib           $deploy
            cp "$path"/QtWidgets.dylib         $deploy
            cp "$path"/QtPrintSupport.dylib    $deploy
            cp "$path"/QtQmlMeta.dylib         $deploy
            cp "$path"/QtQmlModels.dylib       $deploy
            cp "$path"/QtQmlWorkerScript.dylib $deploy
            cp "$path"/QtWebView*.dylib        $deploy

            if [ $engine = "ffmpeg" ]; then

                cp "$path"/QtConcurrent.dylib $deploy
                cp "$path"/QtMultimedia.dylib $deploy
            fi

            cp "$path"/platforms/libqcocoa.dylib $deploy/platforms

            cp "$path"/tls/libqopensslbackend.dylib         $deploy/tls
            cp "$path"/tls/libqsecuretransportbackend.dylib $deploy/tls

            cp "$path"/webview/libqtwebview_darwin.dylib $deploy/webview

            cp "$path"/QtQuick/libqtquick2plugin.dylib $deploy/QtQuick
            cp "$path"/QtQuick/qmldir                  $deploy/QtQuick

            cp "$path"/QtQml/WorkerScript/libworkerscriptplugin.dylib $deploy/QtQml/WorkerScript
            cp "$path"/QtQml/WorkerScript/qmldir                      $deploy/QtQml/WorkerScript

            cp -r "$path"/QtWebView $deploy
        fi
    fi

elif [ $1 = "linux" ]; then

    if [ $qt = "qt4" ]; then

        cp "$path"/libQtCore.so.4        $deploy
        cp "$path"/libQtGui.so.4         $deploy
        cp "$path"/libQtNetwork.so.4     $deploy
        cp "$path"/libQtScript.so.4      $deploy
        cp "$path"/libQtXml.so.4         $deploy
        cp "$path"/libQtXmlPatterns.so.4 $deploy
    else
        if [ $qt = "qt6" ]; then

            mkdir -p $deploy/platforms
            mkdir -p $deploy/xcbglintegrations
            mkdir -p $deploy/tls
            mkdir -p $deploy/webview

            mkdir -p $deploy/QtQuick
            mkdir -p $deploy/QtQml/WorkerScript
        fi

        cp "$path"/libicudata.so.* $deploy
        cp "$path"/libicui18n.so.* $deploy
        cp "$path"/libicuuc.so.*   $deploy

        cp "$path/lib$QtX"Core.so.$qx    $deploy
        cp "$path/lib$QtX"Gui.so.$qx     $deploy
        cp "$path/lib$QtX"Network.so.$qx $deploy
        cp "$path/lib$QtX"Qml.so.$qx     $deploy
        cp "$path/lib$QtX"Xml.so.$qx     $deploy

        if [ $qt = "qt5" ]; then

            cp "$path/lib$QtX"XmlPatterns.so.$qx $deploy
        else
            cp "$path/lib$QtX"Core5Compat.so.$qx     $deploy
            cp "$path/lib$QtX"OpenGL.so.$qx          $deploy
            cp "$path/lib$QtX"Quick.so.$qx           $deploy
            cp "$path/lib$QtX"Widgets.so.$qx         $deploy
            cp "$path/lib$QtX"XcbQpa.so.$qx          $deploy
            cp "$path/lib$QtX"DBus.so.$qx            $deploy
            cp "$path/lib$QtX"QmlMeta.so.$qx         $deploy
            cp "$path/lib$QtX"QmlModels.so.$qx       $deploy
            cp "$path/lib$QtX"QmlWorkerScript.so.$qx $deploy
            cp "$path/lib$QtX"Positioning.so.$qx     $deploy
            cp "$path/lib$QtX"Web*.so.$qx            $deploy

            if [ $engine = "ffmpeg" ]; then

                cp "$path/lib$QtX"Concurrent.so.$qx $deploy
                cp "$path/lib$QtX"Multimedia.so.$qx $deploy
            fi

            # NOTE: Required for the webview.
            cp -r "$path"/resources $deploy

            cp "$path"/QtWebEngineProcess* $deploy

            cp "$path"/platforms/libqxcb.so $deploy/platforms

            cp "$path"/xcbglintegrations/libqxcb-egl-integration.so $deploy/xcbglintegrations
            cp "$path"/xcbglintegrations/libqxcb-glx-integration.so $deploy/xcbglintegrations

            cp "$path"/tls/libqopensslbackend.so $deploy/tls

            cp "$path"/webview/libqtwebview_webengine.so $deploy/webview

            cp "$path"/QtQuick/libqtquick2plugin.so $deploy/QtQuick
            cp "$path"/QtQuick/qmldir               $deploy/QtQuick

            cp "$path"/QtQml/WorkerScript/libworkerscriptplugin.so $deploy/QtQml/WorkerScript
            cp "$path"/QtQml/WorkerScript/qmldir                   $deploy/QtQml/WorkerScript

            cp -r "$path"/QtWebView    $deploy
            cp -r "$path"/QtWebEngine  $deploy
            cp -r "$path"/QtWebChannel $deploy
        fi
    fi

elif [ $1 = "android" ]; then

    if [ $qt != "qt4" ]; then

        cp "$path/lib$QtX"Core_*.so    $deploy
        cp "$path/lib$QtX"Gui_*.so     $deploy
        cp "$path/lib$QtX"Network_*.so $deploy
        cp "$path/lib$QtX"Qml_*.so     $deploy
        cp "$path/lib$QtX"Xml_*.so     $deploy

        if [ $qt = "qt5" ]; then

            cp "$path/lib$QtX"XmlPatterns_*.so $deploy
        else
            cp "$path/lib$QtX"Core5Compat_*.so $deploy

            if [ $engine = "ffmpeg" ]; then

                cp "$path/lib$QtX"Concurrent_*.so $deploy
                cp "$path/lib$QtX"Multimedia_*.so $deploy
            fi
        fi
    fi
fi

#--------------------------------------------------------------------------------------------------
# SSL
#--------------------------------------------------------------------------------------------------

if [ $os = "windows" ]; then

    if [ $qt = "qt4" ]; then

        cp "$path"/libeay32.dll $deploy
        cp "$path"/ssleay32.dll $deploy
    else
        cp "$path"/libssl*.dll    $deploy
        cp "$path"/libcrypto*.dll $deploy
    fi

elif [ $1 = "linux" ]; then

    cp "$path"/libssl.so*    $deploy
    cp "$path"/libcrypto.so* $deploy
fi

#--------------------------------------------------------------------------------------------------
# FFmpeg
#--------------------------------------------------------------------------------------------------

if [ $engine = "ffmpeg" ]; then

    if [ $os = "windows" ]; then

        cp "$path"/sk-*.dll $deploy

    elif [ $1 = "macOS" -o $1 = "linux" ]; then

        cp -P "$path"/libsk-* $deploy
    fi
fi

#--------------------------------------------------------------------------------------------------
# VLC
#--------------------------------------------------------------------------------------------------

if [ $engine = "vlc" ]; then

    if [ $os = "windows" ]; then

        cp -r "$path"/plugins $deploy

        cp "$path"/libvlc*.dll $deploy

    elif [ $1 = "macOS" ]; then

        cp -r "$path"/plugins $deploy

        cp "$path"/libvlc*.dylib $deploy

    elif [ $1 = "linux" ]; then

        cp -r "$path"/vlc $deploy

        cp "$path"/libvlc*.so* $deploy

        if [ -f "$path"/libidn.so* ]; then

            cp "$path"/libidn.so* $deploy
        fi
    fi
fi

#--------------------------------------------------------------------------------------------------
# libtorrent
#--------------------------------------------------------------------------------------------------

if [ $os = "windows" ]; then

    cp "$path"/*torrent-rasterbar.dll $deploy

elif [ $1 = "macOS" ]; then

    cp "$path"/libtorrent-rasterbar.dylib $deploy

elif [ $1 = "linux" ]; then

    cp "$path"/libtorrent-rasterbar*.so* $deploy
fi

echo "-------------"
echo ""

#--------------------------------------------------------------------------------------------------
# tevo
#--------------------------------------------------------------------------------------------------

echo "COPYING $target"

if [ $os = "windows" ]; then

    cp bin/$target.exe $deploy

elif [ $1 = "macOS" ]; then

    cd $deploy

    deployMacOS

    #----------------------------------------------------------------------------------------------
    # VLC

    if [ $engine = "vlc" ]; then

        install_name_tool -change @rpath/libvlccore.dylib \
                                  @loader_path/libvlccore.dylib libvlc.dylib

        otool -L libvlc.dylib
    fi

    #----------------------------------------------------------------------------------------------

    cd -

    codesign --force --deep --sign - deploy/$target.app

elif [ $1 = "linux" ]; then

    cp bin/$target $deploy

    # NOTE: This script is useful for compatibilty. It enforces the application path for libraries.
    cp dist/script/start.sh $deploy

    chmod +x $deploy/start.sh

elif [ $1 = "android" ]; then

    cp bin/lib$target* $deploy
fi

#--------------------------------------------------------------------------------------------------
# backend
#--------------------------------------------------------------------------------------------------

if [ $1 != "android" ]; then

    echo "COPYING backend"

    mkdir -p $deploy/backend/cover

    cp "$backend"/cover/* $deploy/backend/cover

    cp "$backend"/*.vbml $deploy/backend
fi
