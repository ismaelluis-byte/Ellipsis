package com.taskcontrol.service;

import com.taskcontrol.dao.UtilizadorDAO;
import com.taskcontrol.model.Perfil;
import com.taskcontrol.model.Utilizador;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

public class UtilizadorService {
    private final UtilizadorDAO utilizadorDAO = new UtilizadorDAO();
    private final AuthService authService = new AuthService();

    public List<Utilizador> listarTodos() throws SQLException {
        return utilizadorDAO.listarTodos();
    }

    public Optional<Utilizador> procurarPorId(int id) throws SQLException {
        return utilizadorDAO.procurarPorId(id);
    }

    public void criar(String nome, String email, String senha, Perfil perfil, String cargo, Integer departamentoId) throws SQLException {
        validar(nome, email, perfil);

        if (senha == null || senha.isBlank()) {
            throw new IllegalArgumentException("A senha é obrigatória.");
        }
        if (senha.length() < 6) {
            throw new IllegalArgumentException("A senha deve ter pelo menos 6 caracteres.");
        }

        String emailNormalizado = email.trim().toLowerCase();

        // FIX: verificar duplicado ANTES de tentar inserir, para dar mensagem clara
        if (utilizadorDAO.emailJaExiste(emailNormalizado, null)) {
            throw new IllegalArgumentException("Já existe um utilizador com este email.");
        }

        Utilizador utilizador = new Utilizador();
        utilizador.setNome(nome.trim());
        utilizador.setEmail(emailNormalizado);
        utilizador.setSenhaHash(authService.gerarHashSenha(senha));
        utilizador.setPerfil(perfil);
        utilizador.setCargo(cargo != null ? cargo.trim() : null);
        utilizador.setDepartamentoId(departamentoId);
        utilizadorDAO.criar(utilizador);
    }

    public void atualizar(int id, String nome, String email, Perfil perfil, String cargo, Integer departamentoId, boolean ativo) throws SQLException {
        validar(nome, email, perfil);

        String emailNormalizado = email.trim().toLowerCase();

        // FIX: verificar duplicado excluindo o próprio utilizador
        if (utilizadorDAO.emailJaExiste(emailNormalizado, id)) {
            throw new IllegalArgumentException("Já existe outro utilizador com este email.");
        }

        Utilizador utilizador = new Utilizador();
        utilizador.setId(id);
        utilizador.setNome(nome.trim());
        utilizador.setEmail(emailNormalizado);
        utilizador.setPerfil(perfil);
        utilizador.setCargo(cargo != null ? cargo.trim() : null);
        utilizador.setDepartamentoId(departamentoId);
        utilizador.setAtivo(ativo);
        utilizadorDAO.atualizar(utilizador);
    }

    /**
     * Altera a senha apenas se uma nova senha foi fornecida.
     * Em edição, campo vazio = manter senha actual.
     */
    public void alterarSenha(int id, String novaSenha) throws SQLException {
        if (novaSenha == null || novaSenha.isBlank()) {
            return; // senha vazia em edição = não alterar
        }
        if (novaSenha.length() < 6) {
            throw new IllegalArgumentException("A nova senha deve ter pelo menos 6 caracteres.");
        }
        utilizadorDAO.atualizarSenha(id, authService.gerarHashSenha(novaSenha));
    }

    private void validar(String nome, String email, Perfil perfil) {
        if (nome == null || nome.isBlank()) {
            throw new IllegalArgumentException("O nome é obrigatório.");
        }
        if (nome.trim().length() < 2) {
            throw new IllegalArgumentException("O nome deve ter pelo menos 2 caracteres.");
        }
        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException("O email é obrigatório.");
        }
        if (!email.contains("@") || !email.contains(".")) {
            throw new IllegalArgumentException("Informe um email válido.");
        }
        if (perfil == null) {
            throw new IllegalArgumentException("O perfil é obrigatório.");
        }
    }
}