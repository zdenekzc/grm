#!/bin/sh


GLIB_URL="http://download.gnome.org/sources/glib/1.2"
GTK_URL="http://download.gnome.org/sources/gtk+/1.2"

GLIB_VER="1.2.10"
GTK_VER="1.2.10"

# instalation directory
PREFIX="/opt/gtk-1.2"

# build directory
BUILD_DIR="/big/gtk-1.2"

MAKE_OPT=""
# MAKE_OPT="-j4"

CONF_OPT="--host=i386-pc-linux-gnu"

# ---------------------------------------------------------------------------

import () {
   URL_DIR="$1"
   FILE="$2"
   if test ! -f $FILE  ; then
      echo "-- import $FILE --"
      URL="$URL_DIR/$FILE"
      wget $URL
  fi
}

# ---------------------------------------------------------------------------

unpack () {
   DIR="$1"
   FILE="$2"
   if ! test -d $DIR ; then
      echo "-- unpack $FILE --"
      tar xzf $FILE || exit 1
   fi
}

# ---------------------------------------------------------------------------

build () {

   URL_DIR="$1"
   DIR="$2"

   FILE="$DIR.tar.gz"
   NAME="$DIR"

   import $URL_DIR $FILE
   unpack $DIR $FILE

   cd $DIR || exit 1

   if ! test -f "_${NAME}_configured" ; then
      echo "-- configure $NAME --" 
      ./configure --prefix=$PREFIX $CONF_OPT || exit 1
      echo "ready" > "_${NAME}_configured"
   fi

   if ! test -f "_${NAME}_compiled" ; then 
      echo "-- compile $NAME --" 
      make $MAKE_OPT || exit 1
      echo "ready" > "_${NAME}_compiled"
   fi

   if test ! -f "_${NAME}_installed" ; then
      echo "-- install ${NAME} --" 
      make install || exit 1
      echo "ready" > "_${NAME}_installed"
   fi
}

# ---------------------------------------------------------------------------

# -- change directory --
test -d $BUILD_DIR || mkdir $BUILD_DIR
cd $BUILD_DIR || exit

# build $GLIB_URL glib-$GLIB_VER
build $GTK_URL  gtk+-$GTK_VER