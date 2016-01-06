# zmq
## Introduction
To simplify the development of new modules in various languages we provide a [zmq](http://zeromq.org/) interface. This interface is linked with some overhead as the data must be serialized, send over the zmq interface, and then deserialized again. It should be used more as a scripting environment rather than a high-performance one. However, the ease of integrating new scripts and technologies makes it an interesting addition for the BioTracker.

We will use zmq on top of **TCP** as it seems to be the most portable one across various operation systems. Furthermore, we will [PAIR](http://learning-0mq-with-pyzmq.readthedocs.org/en/latest/pyzmq/patterns/pair.html) the _C++_ biotracker interface with its correlating zmq client (written in any language).

###  Architecture
Upon starting the BioTracker application the supporting thread _t2_ is started where the tracking will be executed.
There, different Trackers (virtual class **TrackingAlgorithm.h**) can be executed.
The zmq server is build as an implementation of the TrackingAlgorithm virtual class: it can load any zmq related file (see **File definition**) and executes the BioTracker zmq protocol described below.
At the moment, the BioTracker only allows one tracker to be active at a given time which makes its use for zmq straightforward:  
Upon selecting the zmq Tracker the BioTracker starts the _PAIR_ed zmq server and executes the given zmq client in a sperate Process.
Following, the client sends some settings described below to the server to negotiate general behavior.
The BioTracker then feeds the client with messages until another tracker is selected or the Program shuts down.
When this happens, the zmq client process is torn down and the zmq server in the BioTracker process is turned off.

![G01](https://github.com/justayak/biotracker_bachelorarbeit/blob/master/img/zmq_architecture.png?raw=true)


The different Message types are described in section _Server messages_.
The BioTracker acts as a master who delegates messages/tasks to the zmq client who, in turn, acts as a slave.
The client can be represented as a simple **finite state machine** with the sent messages allowing a transition between states.
The client does not expect the states in any explicit order; however, certain local data might be set or not set according to previous states which are controlled by the BioTracker server who is responsible to orchestrate the right state transitions.


### File definition
The various zmq clients are exposed to the BioTracker with a simple text file with following structure:
* Any line with a leading _#_ will be ignored as comment
* The first none-comment line defines the program to start the client
* The second none-comment line defines the zmq client file
* The file must end on "*.tracker.zmq"

Example:

```
    # File: demo.tracker.zmq
    # use python3
    python3
    # execute the script in the same folder as this text document
    client.py
    # Write more comments
```

### Zmq Client API
Description of the zmq Client API (Will be replaced by Protobuf in near future).

The zmq client executes a simple protocol shown in the following picture:
![](https://github.com/justayak/biotracker_bachelorarbeit/blob/master/img/zmq_client_loop.png?raw=true)

To enable the client to detect what kind of function the server wants him to execute and what kind of data to expect a message type is defined:

#### Server messages

| id | Function | Message Layout |
|----|----------|----------------|
| 0 | Track | ID + matrix description + Raw data |
| 1 | Paint | ID + paint data |
| 2 | Shutdown | ID |
| 3 | PaintOverlay | ID |
| 4 | requestTools | ID |
| 5 | toolsUpdate | ID + Tool id + tool value |

#### Client messages
Similarly, the client can communicate with the zmq server.
This is necessary as the *TrackingAlgorithm* provides some *signales* that execute functions in the BioTracker application.

| Name | Parameters | Description|
|------|------------|------------|
|timeout|INT    |Sets the BioTracker send/receive timeout to INT seconds|

To work with this easily, the server splits the total message into sub messages using ZMQ::SNDMORE. This allows to send multiple messages that can be received and handled one by one while zmq ensures that all message parts will be received and that they will come in order.

#### Zmq Client Settings
Settings for zmq should be handled in the zmq file.

##### Server messages
Description of message types that can be received from the zmq server.
Payload specifies if the client should wait for an additional payload message or if it can execute right away.
Handshake specifies if the server waits for a client response or if the call is _asynchronous_

| Name | id | Description | payload | handshake |
|------|----|-------------|-------------|-----------|
|Close | 0 | Shuts down the zmq client|<ul><li>- [ ] </li></ul> |<ul><li>- [ ] </li></ul> |
|Track | 1 | Next function will track data |<ul><li>- [x] </li></ul>|<ul><li>- [x] </li></ul> |
|Paint | 2 | Paint on the Mat, return Mat to server or paint on Overlay with "QPainter"|<ul><li>- [ ] </li></ul>|<ul><li>- [x] </li></ul> |
|mouseMoveEvent | 4 | Mouse infos for the client |<ul><li>- [ ] </li></ul>|<ul><li>- [ ] </li></ul> |
|mousePressEvent | 5 | Mouse infos for the client |<ul><li>- [ ] </li></ul>|<ul><li>- [ ] </li></ul> |
|mouseReleaseEvent | 6 | Mouse infos for the client |<ul><li>- [ ] </li></ul>|<ul><li>- [ ] </li></ul> |

##### PAINT_OVERLAY_STRING
The PAINT_OVERLAY_STRING is a very easy and simple representation of the QPainter calls ordered by time. The tracking client virtually batches all "draws" on the QPainter and sends the resulting string to the BioTracker where the Message will be converted into real QPainter calls. The single Paint Elements are separated by a ";" symbol.
##### Possible Elements
The following Elements can be attached to the string in any order:

| QPainter p* | Parameters | Example|
|-------------|------------|--------|
|p->setBrush|b(r,g,b,a)|"b(255,255,128,128)"|
|p->setPen|p(r,g,b,a)|"p(255,200,2,255)"|
|p->drawRect|r(x,y,w,h)|"r(15,10,100,120)"|

##### TOOLS_WIDGET_STRING
The TOOLS_WIDGET_STRING gets returned upon requesting the tools widget (id 4).
After that, changes to the widget in the BioTracker are propagated back to the zmq client via the toolsUpdate event. Each tool gets assigned a unique id that must be specified by the zmq client.

Callback types:

| type | id |
|------|----|
|Click | 0 |
|Changed| 1|

##### Possible Elements
The following Elements can be attached to the string in any order while the items are separated by the character ';':

| Widget | Parameters | Example | callback interface | callback interface example |
|--------|------------|---------|--------------------|----------------------------|
|Text    |t(id,text)     |"t(0,Example:)"| None | None |
|Button |b(id,text) | "t(1,Click)"| Click,id | "0,1" |
|Slider |s(id,text,min,max,default)|"s(2,mySlider,0,255,200)"|Changed,id,value| "1,2,230" |
|Divider| d() | "d()" | None | None |
