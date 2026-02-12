public with sharing class LocacaoTriggerHandler {

    public static void validarLocacoes(List<Locacao__c> locacoes) {

        for (Locacao__c loc : locacoes) {

            
            if (loc.Data_de_Fim__c != null && loc.Data_de_Inicio__c != null) {
                if (loc.Data_de_Fim__c < loc.Data_de_Inicio__c) {
                    loc.addError('A Data de Fim não pode ser menor que a Data de Início.');
                }
            }

        
            if (loc.Valor__c != null && loc.Valor__c <= 0) {
                loc.addError('O valor da locação deve ser maior que zero.');
            }

            
            if (loc.Status__c == 'Concluída' && loc.Data_de_Fim__c == null) {
                loc.addError('Para concluir a locação, a Data de Fim deve ser informada.');
            }
        }
    }

    public static void criarTarefaConclusao(
        List<Locacao__c> novasLocacoes,
        Map<Id, Locacao__c> locacoesAntigas
    ) {

        Set<Id> accountIds = new Set<Id>();

        for (Locacao__c loc : novasLocacoes) {
            Locacao__c oldLoc = locacoesAntigas.get(loc.Id);

            if (
                loc.Status__c == 'Concluída' &&
                oldLoc.Status__c != 'Concluída' &&
                loc.Cliente__c != null
            ) {
                accountIds.add(loc.Cliente__c);
            }
        }

        if (accountIds.isEmpty()) {
            return;
        }

        Map<Id, Account> contasMap = new Map<Id, Account>(
            [
                SELECT Id, Vendedor_Responsavel__c
                FROM Account
                WHERE Id IN :accountIds
            ]
        );

        List<Task> tarefas = new List<Task>();

        for (Locacao__c loc : novasLocacoes) {
            Locacao__c oldLoc = locacoesAntigas.get(loc.Id);

            if (
                loc.Status__c == 'Concluída' &&
                oldLoc.Status__c != 'Concluída'
            ) {
                Account acc = contasMap.get(loc.Cliente__c);

                if (acc != null && acc.Vendedor_Responsavel__c != null) {
                    tarefas.add(new Task(
                        OwnerId = acc.Vendedor_Responsavel__c,
                        WhatId = acc.Id,
                        Subject = 'Follow-up de Locação',
                        Description = 'Cliente concluiu locação, realizar follow-up.',
                        Status = 'Not Started',
                        Priority = 'Normal'
                    ));
                }
            }
        }

        if (!tarefas.isEmpty()) {
            insert tarefas;
        }
    }
}
