@IsTest
private class AQP_PC_RipImportiController_Test {
    @IsTest
    static void testCalcolaRipartizioneImporti_returnsTotals_andSameModuleCount() {
        Map<String, Object> inputMap = new Map<String, Object>{
            'startingDate' => '2025-01-01',
            'endDate' => '2025-01-31',
            'regione' => 'Puglia',
            'tipologiaUso' => 'Residente',
            'servizioFognatura' => 'SI',
            'numeroModuloContrattuale' => '3'
        };

        List<Map<String, Object>> moduli = new List<Map<String, Object>>{
            new Map<String, Object>{
                'Id' => '1', 'nomeCognome' => 'Mario Rossi', 'numeroComponentiNucleo' => '3', 'consumoMetriCubi' => '100', 'tipoLettura' => 'Reale'
            },
            new Map<String, Object>{
                'Id' => '2', 'nomeCognome' => 'Luca Bianchi', 'numeroComponentiNucleo' => '2', 'consumoMetriCubi' => '70', 'tipoLettura' => 'Stimata'
            },
            new Map<String, Object>{
                'Id' => '3', 'nomeCognome' => 'Anna Verdi', 'numeroComponentiNucleo' => '4', 'consumoMetriCubi' => '120', 'tipoLettura' => 'Reale'
            }
        };

        Test.startTest();
        AQP_PC_RipartizioneImportiController.ripartizioneTotale rt = AQP_PC_RipartizioneImportiController.calcolaRipartizioneImporti(
            JSON.serialize(inputMap),
            JSON.serialize(moduli)
        );
        Test.stopTest();

        System.assertNotEquals(null, rt);
        System.assertNotEquals(null, rt.ripartizioneModuliList);
        System.assertEquals(3, rt.ripartizioneModuliList.size());
        Set<String> expectedIds = new Set<String>{ '1', '2', '3' };
        System.assert(expectedIds.contains(rt.ripartizioneModuliList[0].idModulo));
        System.assertNotEquals(null, rt.imponibileTotale);
        System.assertNotEquals(null, rt.importoTotaleConIva);
    }

    @IsTest
    static void testCalcolaRipartizioneImporti_emptyModuleList_returnsEmptyRipartizioneList() {
        Map<String, Object> inputMap = new Map<String, Object>{
            'startingDate' => '2025-01-01',
            'endDate' => '2025-01-31',
            'regione' => 'Puglia',
            'tipologiaUso' => 'Residente',
            'servizioFognatura' => 'SI',
            'numeroModuloContrattuale' => '0'
        };

        List<Map<String, Object>> moduli = new List<Map<String, Object>>();

        Test.startTest();
        AQP_PC_RipartizioneImportiController.ripartizioneTotale rt = AQP_PC_RipartizioneImportiController.calcolaRipartizioneImporti(
            JSON.serialize(inputMap),
            JSON.serialize(moduli)
        );
        Test.stopTest();

        System.assertNotEquals(null, rt);
        System.assertNotEquals(null, rt.ripartizioneModuliList);
        System.assertEquals(0, rt.ripartizioneModuliList.size());
    }
}