trigger LocacaoTrigger on Locacao__c (
    before insert,
    before update,
    after update
) {

    if (Trigger.isBefore) {
        LocacaoTriggerHandler.validarLocacoes(Trigger.new);
    }

    if (Trigger.isAfter && Trigger.isUpdate) {
        LocacaoTriggerHandler.criarTarefaConclusao(
            Trigger.new,
            Trigger.oldMap
        );
    }
}
