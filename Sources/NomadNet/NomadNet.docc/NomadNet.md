# ``NomadNet``

Pages, files, and chat rooms served over Reticulum.

## Overview

NomadNet is a Swift translation of Python
[NomadNet](https://github.com/markqvist/NomadNet). It has four parts:

- ``MicronParser`` turns Micron markup into nodes your UI can draw.
- ``NNNode`` serves pages and files.
- ``NomadNetBrowser`` fetches them and keeps history.
- ``RRCManager`` and ``RRCHub`` join chat rooms on RRC (Reticulum Relay Chat) hubs.

To use the package, start with <doc:Usage>. To change it, start with
<doc:Architecture>.

## Topics

### Guides

- <doc:Usage>
- <doc:Micron>
- <doc:Architecture>

### Micron markup

- ``MicronParser``
- ``MicronPage``
- ``MicronNode``
- ``MicronSpan``
- ``MicronStyle``

### Pages and files

- ``NNNode``
- ``NomadNetBrowser``
- ``NomadNetURL``
- ``PageHistory``

### Chat

- ``RRCManager``
- ``RRCHub``
- ``RRCMessage``
- ``RRC``
