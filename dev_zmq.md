# zmq
## introduction
To simplify the development of new modules in various languages we provide a [zmq](http://zeromq.org/) interface. This interface is linked with some overhead as the data must be serialized, send over the zmq interface, and then deserialized again. It should be used more as a scripting environment rather than a high-performance one. However, the ease of integrating new scripts and technologies makes it an interesting addition for the BioTracker.

We will use zmq on top of **TCP** as it seems to be the most portable one across various operation systems. Furthermore, we will [PAIR](http://learning-0mq-with-pyzmq.readthedocs.org/en/latest/pyzmq/patterns/pair.html) the _C++_ biotracker interface with its correlating zmq client (written in any language).

###  architecture
![](https://github.com/justayak/biotracker_bachelorarbeit/blob/master/img/zmq_architecture.png?raw=true)

### zmq Client API
Description of the zmq Client API

| Name | Parameters | Description|
|------|------------|------------|
|SET_TIMEOUT|int   |Sets the BioTracker send/receive timeout to INT seconds|
|READY|             |Notifies the BioTracker that the client is ready to receive data|
|PAINTER_SETBRUSH|(uint8,uint8,uint8,uint8)|Sets the brush of the QPainter|
|PAINTER_SETPEN|(uint8,uint8,uint8,uint8)|Sets the pen of the QPainter|
|PAINTER_DRAW_RECT|(int,int,int,int)|Draws a rect with the QPainter, (x,y,w,h)|
