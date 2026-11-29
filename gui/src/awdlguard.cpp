// SPDX-License-Identifier: LicenseRef-AGPL-3.0-only-OpenSSL

#include <awdlguard.h>

#ifdef Q_OS_MACOS
#include <QProcess>

#include <net/if.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <unistd.h>

static const char *awdl_interface = "awdl0";

static bool AwdlIsUp()
{
	int fd = socket(AF_INET, SOCK_DGRAM, 0);
	if(fd < 0)
		return false;
	struct ifreq ifr = {};
	strlcpy(ifr.ifr_name, awdl_interface, sizeof(ifr.ifr_name));
	bool up = ioctl(fd, SIOCGIFFLAGS, &ifr) == 0 && (ifr.ifr_flags & IFF_UP);
	close(fd);
	return up;
}

static bool SetAwdlUp(bool up)
{
	// -n: fail instead of asking for a password, which nobody could type here
	return QProcess::execute("/usr/bin/sudo",
		{"-n", "/sbin/ifconfig", awdl_interface, up ? "up" : "down"}) == 0;
}
#endif

AwdlGuard::AwdlGuard(ChiakiLog *log, QObject *parent)
	: QObject(parent), log(log)
{
	recheck_timer.setInterval(5000);
	connect(&recheck_timer, &QTimer::timeout, this, &AwdlGuard::Recheck);
}

AwdlGuard::~AwdlGuard()
{
	Release();
}

void AwdlGuard::Engage()
{
#ifdef Q_OS_MACOS
	if(engaged)
		return;
	if(!AwdlIsUp())
	{
		CHIAKI_LOGI(log, "AirDrop radio (awdl0) is already off; keeping it off during the stream");
		engaged = true;
		recheck_timer.start();
		return;
	}
	if(!SetAwdlUp(false))
	{
		CHIAKI_LOGW(log, "Couldn't turn off the AirDrop radio (awdl0), which can freeze the stream every few seconds on Wi-Fi. "
			"Allow it with a sudoers rule for \"/sbin/ifconfig awdl0 down\" and \"/sbin/ifconfig awdl0 up\" without a password.");
		return;
	}
	CHIAKI_LOGI(log, "Turned off the AirDrop radio (awdl0) for the stream");
	engaged = true;
	restore_on_release = true;
	recheck_timer.start();
#endif
}

void AwdlGuard::Release()
{
#ifdef Q_OS_MACOS
	if(!engaged)
		return;
	engaged = false;
	recheck_timer.stop();
	if(!restore_on_release)
		return;
	restore_on_release = false;
	if(SetAwdlUp(true))
		CHIAKI_LOGI(log, "Turned the AirDrop radio (awdl0) back on");
	else
		CHIAKI_LOGW(log, "Couldn't turn the AirDrop radio (awdl0) back on; it comes back after a restart, or with \"sudo ifconfig awdl0 up\"");
#endif
}

void AwdlGuard::Recheck()
{
#ifdef Q_OS_MACOS
	if(!engaged || !AwdlIsUp())
		return;
	if(!SetAwdlUp(false))
	{
		CHIAKI_LOGW(log, "macOS turned the AirDrop radio (awdl0) back on and it couldn't be turned off again");
		recheck_timer.stop();
		return;
	}
	if(!reported_comeback)
	{
		CHIAKI_LOGI(log, "macOS turned the AirDrop radio (awdl0) back on during the stream; turned it off again");
		reported_comeback = true;
	}
#endif
}
