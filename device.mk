LOCAL_PATH := device/samsung/a55x

PRODUCT_SHIPPING_API_LEVEL := 32
PRODUCT_USE_DYNAMIC_PARTITIONS := true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=erofs \
    POSTINSTALL_OPTIONAL_system=true

# Boot control (HIDL 1.2, as in the working TWRP tree)
PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-impl \
    android.hardware.boot@1.2-impl.recovery \
    android.hardware.boot@1.2-service \
    bootctrl.erd8845

PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    fastbootd \
    lpflash lpmake lpunpack

PRODUCT_PACKAGES += \
    otapreopt_script \
    cppreopts.sh \
    update_engine \
    update_verifier \
    update_engine_sideload

PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# Weaver shim for Samsung TEEGRIS decrypt
TARGET_RECOVERY_DEVICE_MODULES += hdeath-weaver-shim android.hardware.weaver-V2-ndk
PRODUCT_PACKAGES += hdeath-weaver-shim

$(call inherit-product, $(LOCAL_PATH)/aera_a55x.mk)
