# PipeWire Server in Docker

Run a PipeWire server in Docker, that can either be fully isolated or communicate directly with the host's ALSA, with an optional PulseAudio interface.

See [wojciech-graj/bluez-speaker-docker](https://github.com/wojciech-graj/bluez-speaker-docker) for an example of using this to create a bluetooth speaker.

## Why?

The entire point of containerization is to require as little as possible from the host, so when deploying containers that use PulseAudio or PipeWire for audio playback on a headless system, there's no good reason to require the audio server to be installed on the host. By running it in a container, we reduce the setup needed when migrating to a new system.

## Example `compose.yaml`

```yaml
  pipewire:
    image: wgraj/pipewire:latest
    container_name: pipewire
    environment:
      - PUID=1000
      - PGID=1000
    cap_add:
      - SYS_NICE
      - IPC_LOCK
    ulimits:
      rtprio: 95
      memlock: -1
    volumes:
      - ./pipewire-runtime:/pipewire # PipeWire/PulseAudio sockets
      - /run/udev:/run/udev:ro # If using ALSA
    devices:
      - /dev/snd:/dev/snd # If using ALSA
```

You can then test that it works by running the following on the host:

```sh
PULSE_SERVER="unix:$(pwd)/pipewire-runtime/pulse/native" paplay /usr/share/sounds/alsa/Front_Center.wav
```

## Usage

To run an arbitrary wpctl command, make an HTTP request to `$PORT/hooks/wpctl`, e.g.

```sh
curl http://localhost:8503/hooks/wpctl -d "status"
```

## Configuration

| Variable              | Value   | Default                          | Explanation                                                                                                                                        |
|-----------------------|---------|----------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------|
| `PUID`                | Numeric | `1000`                           | Unix UID for the container user.                                                                                                                   |
| `PGID`                | Numeric | `1000`                           | Unix GID for the container user.                                                                                                                   |
| `USE_HOST_DBUS`       | `0`/`1` | `0`                              | Use the host's dbus. Requires mounting the `/run/user/<UID>/bus:/pipewire/bus` volume.                                                             |
| `ENABLE_PULSE`        | `0`/`1` | `1`                              | Run `pipewire-pulse` to provide a PulseAudio interface alongside PipeWire.                                                                         |
| `BLUETOOTH_A2DP`      | `0`/`1` | `0`                              | Configure PipeWire to be a speaker instead of a headset over Bluetooth.                                                                            |
| `PORT`                | Numeric | `8503`                           | The HTTP port that the webhook process listens on for wpctl commands.                                                                              |
| `DEFAULT_SINK_VOLUME` | Numeric | `0.064` (40% on the cubic scale) | The default volume. See [device.routes.default-sink-volume](https://pipewire.pages.freedesktop.org/wireplumber/daemon/configuration/settings.html) |
