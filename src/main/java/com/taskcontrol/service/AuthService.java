package com.taskcontrol.service;

import com.taskcontrol.dao.UtilizadorDAO;
import com.taskcontrol.model.Utilizador;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.SQLException;
import java.util.Optional;

public class AuthService {
    private final UtilizadorDAO utilizadorDAO = new UtilizadorDAO();

    public Optional<Utilizador> autenticar(String email, String senha) throws SQLException {
        Optional<Utilizador> utilizador = utilizadorDAO.procurarPorEmail(email);

        if (utilizador.isEmpty()) {
            return Optional.empty();
        }

        Utilizador encontrado = utilizador.get();
        String senhaHash = encontrado.getSenhaHash();

        if (senhaHash != null && senhaHash.startsWith("{PLAIN}")) {
            String senhaTemporaria = senhaHash.substring("{PLAIN}".length());
            if (senha.equals(senhaTemporaria)) {
                utilizadorDAO.atualizarSenha(encontrado.getId(), gerarHashSenha(senha));
                encontrado.setSenhaHash(null);
                return Optional.of(encontrado);
            }
            return Optional.empty();
        }

        if (BCrypt.checkpw(senha, senhaHash)) {
            encontrado.setSenhaHash(null);
            return Optional.of(encontrado);
        }

        return Optional.empty();
    }

    public String gerarHashSenha(String senha) {
        return BCrypt.hashpw(senha, BCrypt.gensalt(10));
    }
}
