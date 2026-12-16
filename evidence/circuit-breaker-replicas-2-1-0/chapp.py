#!/usr/bin/env python3
"""The replicas and the deletion of one CloudHub 2.0 application, with the same Connected App as
../../layers/scripts/cloudhub.py (ANYPOINT_CLIENT_ID_AND_SECRET, CLOUDHUB_ENVIRONMENT). Prints no
credential, token or organisation id.
  chapp.py replicas <app>   the deployment's status and the state of each replica
  chapp.py delete <app>     deletes the deployment
"""
import os
import sys
import urllib.request

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "layers", "scripts"))
import cloudhub as c  # noqa: E402


def main(command, name):
    token, org = c.login()
    _, env = c.environment(token, org)
    base = c.deployments(token, org, env)
    item = next(i for i in c.call(base, token).get("items", []) if i["name"] == name)
    if command == "replicas":
        full = c.call("%s/%s" % (base, item["id"]), token)
        print(full.get("status"), full.get("application", {}).get("status"),
              [(r.get("state"), r.get("currentDeploymentVersion")) for r in full.get("replicas", [])],
              "osv2", (((full.get("application") or {}).get("integrations") or {}).get("services") or {}).get("objectStoreV2"),
              "clustered", (full.get("target") or {}).get("deploymentSettings", {}).get("clustered"))
        return
    if command == "delete":
        req = urllib.request.Request(c.HOST + "%s/%s" % (base, item["id"]), method="DELETE",
                                     headers={"Authorization": "Bearer " + token})
        with urllib.request.urlopen(req, timeout=60) as r:
            print("deleted", name, r.status)


if __name__ == "__main__":
    main(*sys.argv[1:])
