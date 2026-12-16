# IcM discussion examples

These are fictional. Replace the content with verified facts; use only the
sections that help the reader.

## Short follow-up

```html
<div style="font-family:Calibri,Arial,Helvetica,sans-serif;font-size:11pt;line-height:normal;color:rgb(0,0,0)">
  <div>Retries are succeeding again. The last three checks completed without errors.</div>
  <div><br></div>
  <div><strong>Next step:</strong> The service owner will confirm the delayed jobs have finished.</div>
</div>
```

## Engineering addendum

```html
<div style="font-family:Calibri,Arial,Helvetica,sans-serif;font-size:11pt;line-height:normal;color:rgb(0,0,0)">
  <div><strong style="font-size:18px">Engineering addendum: delayed reports</strong></div>
  <div><br></div>
  <div>Reports were delayed while the worker queue drained. New reports are completing normally.</div>
  <div><br></div>
  <div><strong style="font-size:16px">Impact</strong></div>
  <div>Users reported missing reports. We confirmed delayed delivery, not data loss.</div>
  <div><br></div>
  <div><strong style="font-size:16px">Timeline (UTC)</strong></div>
  <div><br></div>
  <table style="border-collapse:collapse;text-align:left;font-family:Calibri,Arial,Helvetica,sans-serif;font-size:11pt;line-height:normal;color:rgb(0,0,0)">
    <thead><tr>
      <th style="border:1px solid #a0a0a0;padding:7px 10px;font-size:16px;color:rgb(0,0,0)">Time</th>
      <th style="border:1px solid #a0a0a0;padding:7px 10px;font-size:16px;color:rgb(0,0,0)">Observation</th>
    </tr></thead>
    <tbody>
      <tr>
        <td style="border:1px solid #a0a0a0;padding:7px 10px;color:rgb(0,0,0)">09:10</td>
        <td style="border:1px solid #a0a0a0;padding:7px 10px;color:rgb(0,0,0)">Queue age exceeded ten minutes.</td>
      </tr>
      <tr>
        <td style="border:1px solid #a0a0a0;padding:7px 10px;color:rgb(0,0,0)">09:45</td>
        <td style="border:1px solid #a0a0a0;padding:7px 10px;color:rgb(0,0,0)">Queue age returned to normal.</td>
      </tr>
    </tbody>
  </table>
  <div><br></div>
  <div><strong style="font-size:16px">Follow-up</strong></div>
  <div>Engineering is investigating why processing slowed. The trigger is not yet confirmed.</div>
</div>
```
