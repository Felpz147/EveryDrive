public with sharing class ClienteMedalhaController {

    @AuraEnabled(cacheable=true)
    public static String getMedalhaUrl(String tipoCliente) {

        if (String.isBlank(tipoCliente)) {
            return null;
        }

        Map<String, String> medalhaPorTipo = new Map<String, String>{
            'Bronze' => '/resource/Medalha_de_Bronze',
            'Prata'  => '/resource/Medalha_de_Prata',
            'Ouro'   => '/resource/Medalha_de_Ouro'
        };

        return medalhaPorTipo.get(tipoCliente);
    }
}
