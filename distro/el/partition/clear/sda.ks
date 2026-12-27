# Partition clearing information
ignoredisk --only-use=sda
clearpart --all --initlabel --drives=sda

# System bootloader configuration

# old unencrypted 
# bootloader --append=" crashkernel=auto" --location=mbr --boot-drive=sda

# generate password 
# grub2-mkpasswd-pbkdf2
bootloader --location=mbr --iscrypted --password=grub.pbkdf2.sha512.10000.9078B7970F98A17EAF12F464511E0B4D7E702E04AFBC900A032186AEFEAF2A53725F114E3D1ECCD11010EC9478D778E8B860CC12D7806DDC25E11B46FE624527.8EA727AD231A4C8BB3BDE532F525CB0572ECFC82300BD3A133EFC25AA53F471E2E650D2E1F28F3C42A743FAF23144E490A3979E073A1B8B6616A913D42F7A0CB   

#sort out invalid partition tables
zerombr
