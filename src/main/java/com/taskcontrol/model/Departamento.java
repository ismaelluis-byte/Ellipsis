package com.taskcontrol.model;

public class Departamento {
    private int id;
    private String nome;

    public Departamento() {}

    public Departamento(int id, String nome) {
        this.id   = id;
        this.nome = nome;
    }

    public int    getId()            { return id;   }
    public void   setId(int id)      { this.id = id; }
    public String getNome()          { return nome;  }
    public void   setNome(String n)  { this.nome = n; }
}
