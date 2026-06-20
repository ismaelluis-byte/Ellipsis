package com.taskcontrol.service;

import com.taskcontrol.dao.DepartamentoDAO;
import com.taskcontrol.model.Departamento;

import java.sql.SQLException;
import java.util.List;

public class DepartamentoService {

    private final DepartamentoDAO dao = new DepartamentoDAO();

    public List<Departamento> listarTodos() throws SQLException {
        return dao.listarTodos();
    }

    public Departamento buscarPorId(int id) throws SQLException {
        return dao.buscarPorId(id);
    }

    public void salvar(Departamento dep) throws SQLException, IllegalArgumentException {
        if (dep.getNome() == null || dep.getNome().isBlank())
            throw new IllegalArgumentException("O nome do departamento não pode estar vazio.");
        if (dao.nomeExiste(dep.getNome(), dep.getId()))
            throw new IllegalArgumentException("Já existe um departamento com esse nome.");
        if (dep.getId() == 0)
            dao.inserir(dep);
        else
            dao.actualizar(dep);
    }

    /**
     * @return true se eliminado com sucesso; false se tem dependências
     */
    public boolean eliminar(int id) throws SQLException {
        return dao.eliminar(id);
    }
}
