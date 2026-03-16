@istest
private with sharing class AQP_ApexEngineFunctions_Test {
    @isTest
    static void callInvokeMethodtest() {
        Test.startTest();
        //split
        new AQP_ApexEngineFunctions().call('split', new Map<String, Object>{
            'input' => new Map<String, Object>{
                'arguments' => new List<String>{ '1;2', ';'}
            },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        });
        //sceltaMultipla
        new AQP_ApexEngineFunctions().call('sceltaMultipla', new Map<String, Object>{
            'input' => new Map<String, Object>{
                'arguments' => new List<String>{ '1', '1#2', '1#2', '1#2'}
            },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        });
        //splitToList
        new AQP_ApexEngineFunctions().call('splitToList', new Map<String, Object>{
            'input' => new Map<String, Object>{
                'arguments' => new List<String>{ '1#2'}
            },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        });
        //sceltaFase
        new AQP_ApexEngineFunctions().call('sceltaFase', new Map<String, Object>{
            'input' => new Map<String, Object>{
                'arguments' => new List<Map<String, Object>>{ new Map<String, Object>{
                    'azioneSceltaValue' => '1',
                    'listaScelta' => '1#2',
                    'listaFase' => '1#2',
                    'listaOperazione' => ''
                }}
            },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        });
        //sceltaOperazione
        new AQP_ApexEngineFunctions().call('sceltaOperazione', new Map<String, Object>{
            'input' => new Map<String, Object>{
                'arguments' => new List<Map<String, Object>>{ new Map<String, Object>{
                    'azioneSceltaValue' => '1',
                    'listaScelta' => '1#2',
                    'listaFase' => '',
                    'listaOperazione' => '1#2'
                }}
            },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        });
        //listToString
        new AQP_ApexEngineFunctions().call('listToString', new Map<String, Object>{
            'input' => new Map<String, Object>{
                'arguments' => new List<String>{ 'errore' }
            },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        });
        Test.stopTest();
    }
}