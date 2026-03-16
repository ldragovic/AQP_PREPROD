@isTest
private class AQP_OmniCustomFunctionsTest {

@isTest
    static void testCallMethodWithValidInput() {
        Map<String, Object> input = new Map<String, Object>{
            'input' => 'exampleInput',
            'options' => 'exampleOptions'
        };
        List<String> arguments = new List<String>();
        arguments.add('ciao caivano');
        arguments.add('ciao AFRAGOLA');
        input.put('arguments', arguments);
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>{
            'action' => 'exampleAction'
        };

        AQP_OmniCustomFunctions apexClass = new AQP_OmniCustomFunctions();
        map<string,object> obj = new map<string,Object>();
        obj.put('input',input);
        obj.put('output',output);
        obj.put('options',options);
        Test.startTest();
        Object result = apexClass.call('splitString', obj);
        Test.stopTest();

    }
}