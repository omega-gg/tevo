# Controllers module

HEADERS += $$SK_CORE/controllers/WController.h \
           $$SK_CORE/controllers/WController_p.h \
           $$SK_CORE/controllers/WControllerApplication.h \
           $$SK_CORE/controllers/WControllerApplication_p.h \
           $$SK_CORE/controllers/WControllerFile.h \
           $$SK_CORE/controllers/WControllerFile_p.h \
           $$SK_CORE/controllers/WControllerXml.h \
           $$SK_CORE/controllers/WControllerNetwork.h \
           $$SK_CORE/controllers/WControllerNetwork_p.h \
           $$SK_CORE/controllers/WControllerDownload.h \
           $$SK_CORE/controllers/WControllerDownload_p.h \
           $$SK_GUI/controllers/WControllerPlaylist.h \
           $$SK_GUI/controllers/WControllerPlaylist_p.h \
           $$SK_MEDIA/controllers/WControllerMedia.h \
           $$SK_MEDIA/controllers/WControllerMedia_p.h \
           $$SK_TORRENT/controllers/WControllerTorrent.h \
           $$SK_TORRENT/controllers/WControllerTorrent_p.h \
           src/controllers/ControllerCore.h \

greaterThan(QT_MAJOR_VERSION, 5): HEADERS += $$SK_CORE/controllers/WControllerDeclarative.h \
                                             $$SK_GUI/controllers/WControllerView.h \
                                             $$SK_GUI/controllers/WControllerView_p.h \

SOURCES += $$SK_CORE/controllers/WController.cpp \
           $$SK_CORE/controllers/WControllerApplication.cpp \
           $$SK_CORE/controllers/WControllerFile.cpp \
           $$SK_CORE/controllers/WControllerXml.cpp \
           $$SK_CORE/controllers/WControllerNetwork.cpp \
           $$SK_CORE/controllers/WControllerDownload.cpp \
           $$SK_GUI/controllers/WControllerPlaylist.cpp \
           $$SK_GUI/controllers/WControllerPlaylist_patch.cpp \
           $$SK_MEDIA/controllers/WControllerMedia.cpp \
           $$SK_TORRENT/controllers/WControllerTorrent.cpp \
           src/controllers/ControllerCore.cpp \

greaterThan(QT_MAJOR_VERSION, 5): SOURCES += $$SK_CORE/controllers/WControllerDeclarative.cpp \
                                             $$SK_GUI/controllers/WControllerView.cpp \
