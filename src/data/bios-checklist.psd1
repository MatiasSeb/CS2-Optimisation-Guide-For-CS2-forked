# Checklist de BIOS. El orden de los grupos es el orden en pantalla.
# Un item es texto, o @{ X = "texto"; When = "etiquetas" } si depende del hardware
# (mismas etiquetas y plantillas {CPU} {RAM} que guides.psd1).
@{
    Groups = @(
        @{ Name = "0. Preparacion"; Items = @(
            "Configuracion actual anotada o fotografiada",
            "Metodo de reset de CMOS ubicado",
            @{ X = "BIOS actualizada (AGESA con fix de SoC)"; When = "amd" },
            @{ X = "BIOS actualizada (microcodigo 0x12B o posterior en 13/14 gen)"; When = "intel" },
            "Load Optimized Defaults cargado",
            @{ X = "Chipset driver AMD desde amd.com"; When = "amd" },
            @{ X = "Chipset y Management Engine de Intel desde intel.com o la web de la placa"; When = "intel" }
        ) }
        @{ Name = "1. Obligatorio FACEIT"; Items = @(
            "Secure Boot = Enabled",
            "CSM / Legacy = Disabled",
            @{ X = "fTPM / AMD PSP fTPM = Enabled"; When = "amd" },
            @{ X = "Intel PTT = Enabled"; When = "intel" },
            @{ X = "SVM Mode (AMD-V) = Enabled"; When = "amd" },
            @{ X = "IOMMU = Enabled"; When = "amd" },
            @{ X = "Intel VT-x = Enabled"; When = "intel" },
            @{ X = "Intel VT-d = Enabled"; When = "intel" },
            "Above 4G Decoding = Enabled",
            "Re-Size BAR = Enabled"
        ) }
        @{ Name = "2. Memoria ({RAM})"; Items = @(
            @{ X = "Perfil EXPO activo y estable"; When = "amd" },
            @{ X = "Perfil XMP activo y estable"; When = "intel" },
            @{ X = "FCLK 2000 con UCLK 1:1"; When = "amd,ddr5" },
            @{ X = "Memoria en Gear 1 (DDR4) o Gear 2 estable (DDR5)"; When = "intel" },
            "TestMem5 anta777 Extreme sin errores",
            "y-cruncher VT3 1 hora sin errores",
            "OCCT Memory 1 hora sin errores",
            "Timings primarios ajustados",
            "tRFC / tREFI ajustados y validados en caliente"
        ) }
        @{ Name = "3. CPU ({CPU})"; Items = @(
            @{ X = "PBO = Advanced, limites Motherboard/Auto"; When = "amd" },
            @{ X = "Curve Optimizer all-core negativo encontrado"; When = "amd" },
            @{ X = "Undervolt por offset encontrado (o Intel Default Settings aplicado)"; When = "intel" },
            "OCCT CPU Linpack 20 min sin errores",
            "OCCT CPU variable 30 min sin errores",
            "CoreCycler pasado varias horas (valida el undervolt en idle)",
            "OCCT 3D Adaptive 30 min sin errores",
            "HWiNFO: contador WHEA en 0",
            "Sin cuelgues en idle durante una semana"
        ) }
        @{ Name = "4. Verificado que NO se toco"; Items = @(
            "BCLK sigue en 100",
            "LLC en Auto",
            @{ X = "SMT sigue Enabled"; When = "amd" },
            @{ X = "Hyper-Threading sigue Enabled"; When = "intel" },
            "Ningun nucleo desactivado desde BIOS"
        ) }
        @{ Name = "5. Mediciones"; Items = @(
            "Linea base medida (3 corridas)",
            "Medicion despues de EXPO / XMP",
            @{ X = "Medicion despues de FCLK"; When = "amd" },
            "Medicion despues del undervolt",
            "Medicion despues de timings"
        ) }
    )
}
