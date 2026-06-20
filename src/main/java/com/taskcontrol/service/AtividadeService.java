package com.taskcontrol.service;

import com.taskcontrol.dao.AtividadeDAO;
import com.taskcontrol.model.Atividade;
import com.taskcontrol.model.EstadoAtividade;
import com.taskcontrol.model.Utilizador;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public class AtividadeService {
    private final AtividadeDAO atividadeDAO = new AtividadeDAO();

    // ---------------------------------------------------------------
    // LISTAGEM
    // ---------------------------------------------------------------

    public List<Atividade> listarPara(Utilizador utilizador) throws SQLException {
        if (utilizador.isAdmin()) {
            return atividadeDAO.listarTodas();
        }
        // FUNCIONARIO vê apenas as suas próprias atividades
        return atividadeDAO.listarPorFuncionario(utilizador.getId());
    }

    public Optional<Atividade> procurarPorId(int id) throws SQLException {
        return atividadeDAO.procurarPorId(id);
    }

    // ---------------------------------------------------------------
    // CRIAR — apenas ADMIN pode criar atividades para qualquer funcionário;
    //         FUNCIONARIO cria para si próprio com estado EM_CURSO
    // ---------------------------------------------------------------

    public void criar(Atividade atividade, Utilizador utilizadorAtual) throws SQLException {
        validar(atividade);

        if (!utilizadorAtual.isAdmin()) {
            // FUNCIONARIO: força os campos que não pode definir
            atividade.setFuncionarioId(utilizadorAtual.getId());
            atividade.setEstado(EstadoAtividade.EM_CURSO);
            atividade.setDataConclusao(null);
            atividade.setSupervisorId(null);
        } else {
            // ADMIN: se marcar como concluída logo na criação, define data
            if (atividade.getEstado() == EstadoAtividade.CONCLUIDO
                    && atividade.getDataConclusao() == null) {
                atividade.setDataConclusao(LocalDate.now());
            }
        }

        atividadeDAO.criar(atividade);
    }

    // ---------------------------------------------------------------
    // EDITAR COMPLETO — exclusivo ADMIN
    // ---------------------------------------------------------------

    public void editarComoAdmin(Atividade atividade) throws SQLException {
        validar(atividade);

        atividadeDAO.procurarPorId(atividade.getId())
                .orElseThrow(() -> new IllegalArgumentException("Atividade não encontrada."));

        if (atividade.getEstado() == EstadoAtividade.CONCLUIDO
                && atividade.getDataConclusao() == null) {
            atividade.setDataConclusao(LocalDate.now());
        }
        atividadeDAO.atualizar(atividade);
    }

    // ---------------------------------------------------------------
    // ALTERAR ESTADO — exclusivo FUNCIONARIO:
    //   só pode mudar EM_CURSO ↔ CONCLUIDO nas suas próprias atividades
    // ---------------------------------------------------------------

    public void alterarEstado(int id, EstadoAtividade novoEstado, String observacoes,
                               Utilizador utilizadorAtual) throws SQLException {

        Atividade existente = atividadeDAO.procurarPorId(id)
                .orElseThrow(() -> new IllegalArgumentException("Atividade não encontrada."));

        // Garantir que o funcionário só altera as suas
        if (!utilizadorAtual.isAdmin()
                && existente.getFuncionarioId() != utilizadorAtual.getId()) {
            throw new IllegalArgumentException("Não tem permissão para alterar esta atividade.");
        }

        LocalDate dataConclusao = existente.getDataConclusao();
        if (novoEstado == EstadoAtividade.CONCLUIDO && dataConclusao == null) {
            dataConclusao = LocalDate.now();
        }
        if (novoEstado == EstadoAtividade.EM_CURSO) {
            dataConclusao = null; // reaberta — limpa data de conclusão
        }

        atividadeDAO.atualizarEstado(id, novoEstado, dataConclusao, observacoes);
    }

    // ---------------------------------------------------------------
    // ELIMINAR — exclusivo ADMIN
    // ---------------------------------------------------------------

    public void eliminar(int id, Utilizador utilizadorAtual) throws SQLException {
        if (!utilizadorAtual.isAdmin()) {
            throw new IllegalArgumentException("Funcionários não podem eliminar atividades.");
        }
        atividadeDAO.procurarPorId(id)
                .orElseThrow(() -> new IllegalArgumentException("Atividade não encontrada."));
        atividadeDAO.eliminar(id);
    }

    // ---------------------------------------------------------------
    // PERMISSÕES (usado pelo servlet para controlo de visibilidade no JSP)
    // ---------------------------------------------------------------

    /**
     * ADMIN pode editar tudo.
     * FUNCIONARIO só pode alterar o estado das suas próprias atividades.
     */
    public boolean podeAlterar(Atividade atividade, Utilizador utilizador) {
        if (utilizador.isAdmin()) return true;
        return atividade.getFuncionarioId() == utilizador.getId();
    }

    public boolean podeEliminar(Utilizador utilizador) {
        return utilizador.isAdmin();
    }

    // ---------------------------------------------------------------
    // VALIDAÇÃO
    // ---------------------------------------------------------------

    private void validar(Atividade atividade) {
        if (atividade.getDepartamentoId() <= 0) {
            throw new IllegalArgumentException("O departamento é obrigatório.");
        }
        if (atividade.getFuncionarioId() <= 0) {
            throw new IllegalArgumentException("O funcionário é obrigatório.");
        }
        if (atividade.getAtividade() == null || atividade.getAtividade().isBlank()) {
            throw new IllegalArgumentException("A descrição da atividade é obrigatória.");
        }
        if (atividade.getAtividade().trim().length() < 3) {
            throw new IllegalArgumentException("A descrição deve ter pelo menos 3 caracteres.");
        }
        if (atividade.getDataInicio() == null) {
            throw new IllegalArgumentException("A data de início é obrigatória.");
        }
        if (atividade.getDataConclusao() != null
                && atividade.getDataConclusao().isBefore(atividade.getDataInicio())) {
            throw new IllegalArgumentException("A data de conclusão não pode ser anterior à data de início.");
        }
    }
}