#!/usr/bin/env python3
"""
jsview.py — HTTP server pro js-view (EasyUI IDE v prohlížeči).

Servuje adresář lang/js/view/ (jsview.html, lexer.js, cmm_parser.js,
cmm_product.js, demo.cc) a navíc:

    POST /parse  tělo požadavku = C-- zdroj → produkt přes product.py
                 (cmm_comp se skutečnými predikáty), viz lang/rust/view

Spuštění (make run):  python3 jsview.py -p 1234
Prohlížeč:            http://localhost:1234/jsview.html
"""

from __future__ import print_function

try :
   from socketserver import TCPServer
   from http.server import SimpleHTTPRequestHandler
except ImportError :
   from SocketServer import TCPServer
   from SimpleHTTPServer import SimpleHTTPRequestHandler

import os, sys, socket, subprocess, tempfile, optparse

HERE = os.path.dirname (os.path.abspath (__file__))
ROOT = os.path.abspath (os.path.join (HERE, "..", "..", ".."))


class Handler (SimpleHTTPRequestHandler) :

   def do_GET (self) :
      SimpleHTTPRequestHandler.do_GET (self)

   def do_POST (self) :
      if self.path != "/parse" :
         self.send_error (404, "unknown endpoint")
         return

      length = int (self.headers.get ("Content-Length", "0"))
      source = self.rfile.read (length).decode ("utf-8")

      fd, path = tempfile.mkstemp (suffix = ".cc", prefix = "js-view-")
      try :
         with os.fdopen (fd, "w") as f :
            f.write (source)
         proc = subprocess.run (
            ["python3", os.path.join (HERE, "product.py"), path],
            capture_output = True, text = True, timeout = 60, cwd = ROOT)
         output = proc.stdout
         if output == "" :
            output = proc.stderr
      finally :
         os.unlink (path)

      data = output.encode ("utf-8")
      self.send_response (200)
      self.send_header ("Content-Type", "text/plain; charset=utf-8")
      self.send_header ("Content-Length", str (len (data)))
      self.end_headers ()
      self.wfile.write (data)


options = optparse.OptionParser ()
options.add_option ("-p", "--port", dest = "port", default = 1234,
                     action = "store",
                     help = "Web server TCP port number")
(opts, args) = options.parse_args ()
port = int (opts.port)

# statické soubory servuj z adresáře view bez ohledu na cwd
os.chdir (HERE)

server = TCPServer (("", port), Handler)
server.socket.setsockopt (socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)

print ("js-view: serving %s at http://localhost:%d/jsview.html" %
       (HERE, port))
try :
   server.serve_forever ()
except KeyboardInterrupt :
   print ("Control C received, shutting down the web server")
finally :
   server.socket.close ()
