;; 系统模块
(use-modules (gnu))
(use-modules (gnu bootloader))
(use-modules (guix channels))
(use-service-modules cups desktop networking ssh xorg)

(operating-system
  ;; 基本系统设置
  (locale "en_US.utf8")
  (timezone "Asia/Shanghai")
  (keyboard-layout (keyboard-layout "us"))
  (host-name "guix")

  ;; 用户配置
  (users
    (cons*
      (user-account
	(name "guix")
	(comment "Guix")
	(group "users")
	(home-directory "/home/guix")
	(supplementary-groups
	  '("wheel" "netdev" "audio" "video")))
      %base-user-accounts))

  ;; 服务配置
  (services
    (append
      (list
	(service openssh-service-type)
	(service dhcpcd-service-type)
	(service ntp-service-type)
	(service xfce-desktop-service-type)
	(service slim-service-type)
	(service gpm-service-type))
      (modify-services
	%base-services
	(guix-service-type
	  config =>
	  (guix-configuration
	    (inherit config)

	    ;; 二进制 substitute 镜像
	    (substitute-urls
	      '("https://mirror.sjtu.edu.cn/guix"
		"https://mirrors.tuna.tsinghua.edu.cn/guix"
		"https://mirrors.bfsu.edu.cn/guix"
		"https://ci.guix.gnu.org"))

	    ;; Guix channel 镜像（供 system reconfigure 使用）
	    (channels
	      (list
		(channel
		  (name 'guix)
		  (url "https://mirror.sjtu.edu.cn/git/guix.git")
		  (branch "master")))))))))

  (bootloader (bootloader-configuration
		(bootloader grub-bootloader)
		(targets (list "/dev/vda"))
		(keyboard-layout keyboard-layout)))
  (swap-devices (list (swap-space
			(target (uuid
				  "5c2affc9-adaa-49aa-aae4-dd18596dd85f")))))

  ;; The list of file systems that get "mounted".  The unique
  ;; file system identifiers there ("UUIDs") can be obtained
  ;; by running 'blkid' in a terminal.
  (file-systems (cons* (file-system
			 (mount-point "/")
			 (device (uuid
				   "21dd0d40-964b-4735-a3ed-0d63023daf6d"
				   'ext4))
			 (type "ext4")) %base-file-systems)))

