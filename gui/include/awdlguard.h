// SPDX-License-Identifier: LicenseRef-AGPL-3.0-only-OpenSSL

#ifndef CHIAKI_AWDLGUARD_H
#define CHIAKI_AWDLGUARD_H

#include <chiaki/log.h>

#include <QObject>
#include <QTimer>

/**
 * Keeps macOS's AirDrop radio (the awdl0 interface) down while a stream runs.
 *
 * AWDL makes the Wi-Fi card hop to another channel every few seconds, which holds back the
 * stream's packets for up to half a second and then delivers them in a burst: the picture
 * freezes and frames get corrupted. Engage() turns it off and Release() turns it back on,
 * but only if it was on before. macOS sometimes brings it back mid-stream, so it is checked
 * again every few seconds.
 *
 * Changing an interface needs root. The guard runs `sudo -n /sbin/ifconfig awdl0 down|up`,
 * which never prompts: without a sudoers rule allowing exactly those two commands it fails
 * at once, logs how to allow it, and the stream goes on unchanged. Does nothing on other
 * systems.
 */
class AwdlGuard : public QObject
{
	Q_OBJECT

	public:
		explicit AwdlGuard(ChiakiLog *log, QObject *parent = nullptr);
		~AwdlGuard() override;

		void Engage();
		void Release();

	private:
		void Recheck();

		ChiakiLog *log;
		QTimer recheck_timer;
		bool engaged = false;
		bool restore_on_release = false;
		bool reported_comeback = false;
};

#endif // CHIAKI_AWDLGUARD_H
