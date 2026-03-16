global class AQP_OmniCustomFunctions implements Callable
{
    /*
        inputs - arguments - List<Object> of passed in arguments
        output - result - The result of the Function being called. Supports single Object values, List<Object> or Map<String, Object>
    */
    public Object call(String action, Map<String, Object> args) {

        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');

        return invokeMethod(action, input, output, options);
    }

    global Boolean invokeMethod(String methodName, Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options)
    {
        if (methodName == 'splitString')
        {
            List<Object> arguments = (List<Object>)inputs.get('arguments');
            output.put('result', splitString(arguments));
        }
        return true;
    }
    public List<String> splitString(List<Object> arguments)
    {
        String params = (String)arguments[0];
        String splitRegExp = (String)arguments[1];
        
        List<String> arrayStr = params.split(splitRegExp,0);
        return arrayStr;
    }
}