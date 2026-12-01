#!/usr/bin/env qore
# -*- mode: qore; indent-tabs-mode: nil -*-
# Copyright (C) 2026 Qore Technologies, s.r.o.
# sends messages of several short string frames through CLIENT/SERVER sockets and prints what is received; run by
# zmq-short-string-frames.qtest in each execution mode (qore#8219)

%modern
%prepend-module-path ${SCRIPT_DIR}/../build
%requires zmq

ZContext zctx();
ZSocketServer server(zctx, "tcp://127.0.0.1:*");
ZSocketClient client(zctx, server.endpoint());

# type names are short strings, which some execution modes store in the value itself, without a string object
list<string> frames = (type(1), type(1.5), type(True), type(NOTHING));

list<string> sub pop_all(ZMsg msg) {
    list<string> l = ();
    while (msg.size()) {
        l += msg.popStr();
    }
    return l;
}

client.send(frames[0], frames[1], frames[2], frames[3]);
ZMsg msg = server.recvMsg();
int rid = msg.routingId();
printf("send: %y\n", pop_all(msg));

server.sendTo(rid, frames[0], frames[1], frames[2], frames[3]);
printf("sendTo: %y\n", pop_all(client.recvMsg()));
